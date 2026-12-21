//! AArch64 NEON hex encoding, decoding, and validation backend.
//!
//! Processes 16 bytes at a time (encode/check) or 32 hex characters at a time
//! (decode). Decode and check use bounded prefix and suffix loads for short tails.
//!
//! # Encoding algorithm
//!
//! 1. Load a 16-byte hex character LUT (`0123456789abcdef` or uppercase) into
//!    a NEON register.
//! 2. Main loop processes 32 bytes (2x16) per iteration for reduced loop
//!    overhead. For each 16-byte chunk of input:
//!    a. Split each byte into high nibble (`byte >> 4`) and low nibble
//!       (`byte & 0x0F`).
//!    b. Use `vqtbl1q_u8` (table lookup) to convert each nibble to its
//!       ASCII hex character.
//!    c. Interleave the high and low nibble results with `vzipq_u8` so
//!       that each input byte produces two adjacent hex characters.
//!    d. Store the resulting 32 bytes to the output buffer.
//! 3. Handle a remaining aligned 16-byte chunk if present.
//! 4. For the final < 16 bytes, if the remaining tail is >= 4 bytes and the
//!    total input is >= 16 bytes, use an overlapping NEON read of the last 16
//!    input bytes (the overlapping portion produces identical output, so the
//!    overwrite is harmless). Tiny tails (< 4 bytes) or inputs < 16 bytes fall
//!    back to scalar, as scalar is cheaper for very short sequences.
//!
//! # Decoding algorithm (Mula-Langdale variant)
//!
//! Processes 32 hex ASCII bytes (two 16-byte NEON vectors) into 16 output bytes
//! per iteration:
//!
//! 1. **Digit path**: For each byte, compute
//!    `saturating_sub(byte.add(0xC6), 6) - 0xF0`. This yields nibble
//!    values 0-9 for ASCII digits `'0'`-`'9'`, and garbage (>= 16) for
//!    non-digit characters.
//!    Explanation: `'0'` is 0x30; `0x30 + 0xC6 = 0xF6` (wrapping u8).
//!    `saturating_sub(0xF6, 6) = 0xF0`, then `0xF0 - 0xF0 = 0`. For `'9'`
//!    (0x39): `0x39 + 0xC6 = 0xFF`, `sat_sub(0xFF, 6) = 0xF9`,
//!    `0xF9 - 0xF0 = 9`.
//!
//! 2. **Letter path**: Case-fold with `byte & 0xDF` (clears bit 5), then
//!    compute `saturating_add((folded - 'A'), 10)`. This yields 10-15 for
//!    `'A'`-`'F'` / `'a'`-`'f'`, and values >= 16 for non-letter characters
//!    (because `'G'` and above produce 16+).
//!
//! 3. **Merge**: `vminq_u8(digit_result, alpha_result)` — the valid path
//!    always produces a value in 0-15, while the invalid path produces >= 16,
//!    so `min` selects the correct one.
//!
//! 4. **Validate**: `vqaddq_u8(nibbles, splat(0x70))` — saturating add of 112.
//!    Valid nibbles (0-15) become 112-127 (MSB clear). Invalid nibbles (>= 16)
//!    saturate to >= 128 (MSB set). The high bits are reduced with `vmaxvq_u8`
//!    across the whole input; if any byte ends with MSB set the function
//!    returns [`InvalidEncoding`]. The public API surfaces only a yes/no
//!    result — no per-byte error position — so the SIMD pass keeps decoding
//!    all chunks without short-circuiting (constant-time over the valid path).
//!
//! 5. **Pack**: Use `vuzpq_u8` to deinterleave odd/even nibbles (hi nibbles
//!    and lo nibbles into separate vectors), then `(hi << 4) | lo` to combine
//!    them into output bytes.
//!
//! 6. The tail uses two overlapping blocks aligned to hex character pairs.
//!
//! # Check algorithm
//!
//! For each 16-byte chunk (2× unrolled to 32 bytes/iter in the hot loop),
//! performs two parallel unsigned-wrap range checks:
//! - `(byte - '0') <= 9` (digits `'0'`–`'9'`)
//! - `((byte | 0x20) - 'a') <= 5` (letters `'A'`–`'F'` / `'a'`–`'f'`)
//!
//! OR the two masks together; every lane is `0xFF` iff valid. AND-accumulate
//! across chunks and reduce once at exit with `vminvq_u8` (`0xFF` ⇒ all valid).
//! Tail bytes (< 16) are checked in one vector with repeated input bytes.

#![allow(clippy::doc_overindented_list_items)]

use super::InvalidEncoding;
use crate::backend::scalar;
use core::arch::aarch64::*;

/// Load the lower- or upper-case hex alphabet into a NEON register.
#[inline(always)]
fn hex_lut(upper: bool) -> uint8x16_t {
    let bytes: [u8; 16] = if upper {
        *b"0123456789ABCDEF"
    } else {
        *b"0123456789abcdef"
    };
    // SAFETY: Loading a constant 16-byte array into a NEON register.
    unsafe { vld1q_u8(bytes.as_ptr()) }
}

/// NEON hex encoder — processes 32 input bytes (producing 64 hex chars) per
/// main loop iteration using 2x-unrolled table lookup. A single remaining
/// 16-byte chunk is handled separately, and the final < 16 bytes use an
/// overlapping NEON read (re-encoding the last 16 bytes) when the tail is
/// >= 4 bytes and the total input is >= 16 bytes; otherwise scalar is used.
///
/// # Safety
///
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len * 2` bytes.
/// - The `src[..byte_len]` and `dst[..byte_len * 2]` regions must not overlap.
#[target_feature(enable = "neon")]
pub unsafe fn encode(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize, upper: bool) {
    let lut = hex_lut(upper);
    // `vdupq_n_u8` and the arithmetic / shuffle intrinsics are safe under
    // `#[target_feature(enable = "neon")]`; only pointer loads/stores and
    // pointer arithmetic require `unsafe`.
    let mask_lo = vdupq_n_u8(0x0F);

    // Save the original total length for the overlapping-tail heuristic.
    let orig_byte_len = byte_len;

    // Process 32 bytes (2x16) per iteration to reduce loop overhead
    // and give the OoO engine more independent work per iteration.
    while byte_len >= 32 {
        // SAFETY: `byte_len >= 32` guarantees src is readable for 32 bytes.
        let (chunk_a, chunk_b) = unsafe { (vld1q_u8(src), vld1q_u8(src.add(16))) };

        // Process chunk A.
        let hi_a = vshrq_n_u8::<4>(chunk_a);
        let lo_a = vandq_u8(chunk_a, mask_lo);
        let hi_hex_a = vqtbl1q_u8(lut, hi_a);
        let lo_hex_a = vqtbl1q_u8(lut, lo_a);
        let zipped_a = vzipq_u8(hi_hex_a, lo_hex_a);

        // Process chunk B.
        let hi_b = vshrq_n_u8::<4>(chunk_b);
        let lo_b = vandq_u8(chunk_b, mask_lo);
        let hi_hex_b = vqtbl1q_u8(lut, hi_b);
        let lo_hex_b = vqtbl1q_u8(lut, lo_b);
        let zipped_b = vzipq_u8(hi_hex_b, lo_hex_b);

        // SAFETY: `byte_len >= 32` guarantees dst is writable for 64 bytes
        // and advancing src/dst stays within bounds.
        unsafe {
            vst1q_u8(dst, zipped_a.0);
            vst1q_u8(dst.add(16), zipped_a.1);
            vst1q_u8(dst.add(32), zipped_b.0);
            vst1q_u8(dst.add(48), zipped_b.1);
            src = src.add(32);
            dst = dst.add(64);
        }
        byte_len -= 32;
    }

    // Handle a remaining 16-byte chunk if `byte_len >= 16`.
    // (There can be at most one, since the 2x loop handles pairs.)
    if byte_len >= 16 {
        // SAFETY: `byte_len >= 16` guarantees src is readable for 16 bytes.
        let chunk = unsafe { vld1q_u8(src) };
        let hi_nibbles = vshrq_n_u8::<4>(chunk);
        let lo_nibbles = vandq_u8(chunk, mask_lo);
        let hi_hex = vqtbl1q_u8(lut, hi_nibbles);
        let lo_hex = vqtbl1q_u8(lut, lo_nibbles);
        let zipped = vzipq_u8(hi_hex, lo_hex);
        // SAFETY: `byte_len >= 16` guarantees dst is writable for 32 bytes.
        unsafe {
            vst1q_u8(dst, zipped.0);
            vst1q_u8(dst.add(16), zipped.1);
            src = src.add(16);
            dst = dst.add(32);
        }
        byte_len -= 16;
    }

    // Handle the final < 16 bytes. Use an overlapping NEON read of the last
    // 16 input bytes when the tail is >= 4 bytes (worth the SIMD overhead)
    // and the total input is >= 16 bytes (so the overlap is valid). For
    // tiny tails (< 4 bytes) the scalar path is cheaper.
    if byte_len > 0 {
        if byte_len >= 4 && orig_byte_len >= 16 {
            // SAFETY: `orig_byte_len >= 16` and `byte_len < 16`, so backing up
            // by `16 - byte_len` lands within the original input/output buffers.
            let (overlap_src, overlap_dst) = unsafe { (src.sub(16 - byte_len), dst.sub(32 - byte_len * 2)) };
            // SAFETY: `overlap_src` is valid for 16 reads.
            let chunk = unsafe { vld1q_u8(overlap_src) };
            let hi_nibbles = vshrq_n_u8::<4>(chunk);
            let lo_nibbles = vandq_u8(chunk, mask_lo);
            let hi_hex = vqtbl1q_u8(lut, hi_nibbles);
            let lo_hex = vqtbl1q_u8(lut, lo_nibbles);
            let zipped = vzipq_u8(hi_hex, lo_hex);
            // SAFETY: `overlap_dst` is valid for 32 writes.
            unsafe {
                vst1q_u8(overlap_dst, zipped.0);
                vst1q_u8(overlap_dst.add(16), zipped.1);
            }
        } else {
            // SAFETY: `src` is valid for `byte_len` reads,
            // `dst` is valid for `byte_len * 2` writes.
            unsafe { scalar::encode_inner(src, dst, byte_len, upper) };
        }
    }
}

/// Repeat the first and last blocks into 16-byte vectors.
/// The width `w` is the largest power of two at most `n`, so `w <= n < 2*w`.
/// The blocks cover all input bytes. Duplicate checks are harmless.
///
/// # Safety
///
/// `src` must be readable for `n` bytes, 1..=31. Requires NEON.
#[inline]
#[target_feature(enable = "neon")]
unsafe fn load_ends(src: *const u8, n: usize) -> (uint8x16_t, uint8x16_t) {
    debug_assert!((1..32).contains(&n));
    // SAFETY: both reads stay inside src[..n]. No alignment is required.
    unsafe {
        if n >= 16 {
            (vld1q_u8(src), vld1q_u8(src.add(n - 16)))
        } else if n >= 8 {
            let a = vld1_u8(src);
            let b = vld1_u8(src.add(n - 8));
            (vcombine_u8(a, a), vcombine_u8(b, b))
        } else if n >= 4 {
            let a = vdupq_n_u32(src.cast::<u32>().read_unaligned());
            let b = vdupq_n_u32(src.add(n - 4).cast::<u32>().read_unaligned());
            (vreinterpretq_u8_u32(a), vreinterpretq_u8_u32(b))
        } else if n >= 2 {
            let a = vdupq_n_u16(src.cast::<u16>().read_unaligned());
            let b = vdupq_n_u16(src.add(n - 2).cast::<u16>().read_unaligned());
            (vreinterpretq_u8_u16(a), vreinterpretq_u8_u16(b))
        } else {
            let a = vdupq_n_u8(src.read());
            (a, a)
        }
    }
}

/// NEON hex decoder — processes all bytes without early exit (constant-time).
///
/// Accumulates error bits across all chunks and returns `Err(InvalidEncoding)`
/// at the end if any invalid character was encountered. Does not reveal the
/// position of the invalid character.
///
/// See module-level documentation for the full algorithm description.
///
/// # Safety
///
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[target_feature(enable = "neon")]
#[doc(hidden)]
pub unsafe fn decode_inner(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize) -> u8 {
    // Hoist all broadcast constants out of the loop so LLVM doesn't need to
    // prove them loop-invariant.
    let c_c6 = vdupq_n_u8(0xC6);
    let c_six = vdupq_n_u8(6);
    let c_f0 = vdupq_n_u8(0xF0);
    let c_df = vdupq_n_u8(0xDF);
    let c_a = vdupq_n_u8(b'A');
    let c_ten = vdupq_n_u8(10);
    let c_validate = vdupq_n_u8(0x70);

    // OR-accumulate per-iter check vectors and reduce once at exit, replacing
    // the per-iter cross-lane `vmaxvq_u8` with a single-cycle `orr.16b`.
    // Do NOT mirror this on x86 — `pmovmskb` runs on a port disjoint from
    // the SIMD ALU on Zen, where the same transform regresses; see the
    // module-level note in backend/x86.rs.
    let mut acc_check = vdupq_n_u8(0);

    let decode_chunk = |v0, v1| {
        let nib0 = decode_nibbles_with_consts(v0, c_c6, c_six, c_f0, c_df, c_a, c_ten);
        let nib1 = decode_nibbles_with_consts(v1, c_c6, c_six, c_f0, c_df, c_a, c_ten);

        // Validate: saturating add with 0x70 (112). Valid nibbles (0-15)
        // → 112-127 (MSB clear). Invalid (>= 16) → >= 128 (MSB set).
        let check0 = vqaddq_u8(nib0, c_validate);
        let check1 = vqaddq_u8(nib1, c_validate);
        let flags = vorrq_u8(check0, check1);

        // Pack: deinterleave hi/lo nibbles, then combine.
        let deinterleaved = vuzpq_u8(nib0, nib1);
        let combined = vorrq_u8(vshlq_n_u8::<4>(deinterleaved.0), deinterleaved.1);
        (combined, flags)
    };

    // NEON: 16 output bytes per iteration (32 hex chars).
    while byte_len >= 16 {
        // SAFETY: `byte_len >= 16` so `src` is valid for 32 reads.
        let (v0, v1) = unsafe { (vld1q_u8(src), vld1q_u8(src.add(16))) };

        let (combined, flags) = decode_chunk(v0, v1);
        acc_check = vorrq_u8(acc_check, flags);

        // SAFETY: `byte_len >= 16` guarantees src/dst remain in bounds.
        unsafe {
            vst1q_u8(dst, combined);
            src = src.add(32);
            dst = dst.add(16);
        }
        byte_len -= 16;
    }

    if byte_len != 0 {
        // SAFETY: 2..=30 characters remain. Both loads start on pair boundaries.
        let (a, b) = unsafe { load_ends(src, 2 * byte_len) };
        let (packed, flags) = decode_chunk(a, b);
        acc_check = vorrq_u8(acc_check, flags);

        // SAFETY: the first and last blocks are each at most byte_len
        // bytes. The suffix begins at lane 8. Stores agree on any overlap.
        unsafe {
            let end = dst.add(byte_len);
            if byte_len >= 8 {
                vst1_u8(dst, vget_low_u8(packed));
                vst1_u8(end.sub(8), vget_high_u8(packed));
            } else if byte_len >= 4 {
                let v = vreinterpretq_u32_u8(packed);
                dst.cast::<u32>().write_unaligned(vgetq_lane_u32::<0>(v));
                end.sub(4).cast::<u32>().write_unaligned(vgetq_lane_u32::<2>(v));
            } else if byte_len >= 2 {
                let v = vreinterpretq_u16_u8(packed);
                dst.cast::<u16>().write_unaligned(vgetq_lane_u16::<0>(v));
                end.sub(2).cast::<u16>().write_unaligned(vgetq_lane_u16::<4>(v));
            } else {
                dst.write(vgetq_lane_u8::<0>(packed));
            }
        }
    }

    vmaxvq_u8(acc_check) & 0x80
}

/// Decode hex using NEON, returning an error if any input byte is invalid.
///
/// # Safety
///
/// The safety requirements of [`decode_inner`] apply.
#[target_feature(enable = "neon")]
pub unsafe fn decode(src: *const u8, dst: *mut u8, byte_len: usize) -> Result<(), InvalidEncoding> {
    // SAFETY: forwarded from caller.
    if unsafe { decode_inner(src, dst, byte_len) } != 0 {
        Err(InvalidEncoding)
    } else {
        Ok(())
    }
}

/// Decode a 16-byte NEON vector of hex ASCII characters into nibble values,
/// using pre-hoisted broadcast constants to avoid redundant `vdupq_n_u8` calls
/// inside the hot loop.
///
/// Uses two parallel paths (digit and letter) merged with `vminq_u8`.
#[inline]
#[target_feature(enable = "neon")]
fn decode_nibbles_with_consts(
    v: uint8x16_t,
    c_c6: uint8x16_t,
    c_six: uint8x16_t,
    c_f0: uint8x16_t,
    c_df: uint8x16_t,
    c_a: uint8x16_t,
    c_ten: uint8x16_t,
) -> uint8x16_t {
    let shifted = vaddq_u8(v, c_c6);
    let clamped = vqsubq_u8(shifted, c_six);
    let digit = vsubq_u8(clamped, c_f0);

    let folded = vandq_u8(v, c_df);
    let alpha_offset = vsubq_u8(folded, c_a);
    let alpha = vqaddq_u8(alpha_offset, c_ten);

    vminq_u8(digit, alpha)
}

#[inline]
#[target_feature(enable = "neon")]
fn check_chunk(
    v: uint8x16_t,
    c_0: uint8x16_t,
    c_9: uint8x16_t,
    c_20: uint8x16_t,
    c_a: uint8x16_t,
    c_5: uint8x16_t,
) -> uint8x16_t {
    let is_digit = vcleq_u8(vsubq_u8(v, c_0), c_9);
    let is_letter = vcleq_u8(vsubq_u8(vorrq_u8(v, c_20), c_a), c_5);
    vorrq_u8(is_digit, is_letter)
}

/// NEON hex validator — checks that every byte in `input` is a valid hex
/// ASCII character, processing 32 bytes (2×16) per main loop iteration.
///
/// Uses unsigned-wrap digit and case-folded letter range checks, AND-accumulated
/// across all chunks without early exit (constant-time), and reduced once at
/// exit with `vminvq_u8`.
#[inline]
#[target_feature(enable = "neon")]
fn check_inner_neon(mut input: &[u8]) -> u8 {
    let c_0 = vdupq_n_u8(b'0');
    let c_9 = vdupq_n_u8(9);
    let c_20 = vdupq_n_u8(0x20);
    let c_a = vdupq_n_u8(b'a');
    let c_5 = vdupq_n_u8(5);
    // AND-accumulate per-iter `valid` vectors and reduce once at exit:
    // lane i of `acc_valid` stays 0xFF iff every chunk had lane i = 0xFF.
    // Do NOT mirror this on x86 — `pmovmskb` runs on a port disjoint from
    // the SIMD ALU on Zen, where the same transform regresses; see the
    // module-level note in backend/x86.rs.
    let mut acc_valid = vdupq_n_u8(0xFF);

    while input.len() >= 32 {
        // SAFETY: `input.len() >= 32` so the pointer is valid for 32 reads.
        let (v0, v1) = unsafe { (vld1q_u8(input.as_ptr()), vld1q_u8(input.as_ptr().add(16))) };
        let valid0 = check_chunk(v0, c_0, c_9, c_20, c_a, c_5);
        let valid1 = check_chunk(v1, c_0, c_9, c_20, c_a, c_5);
        acc_valid = vandq_u8(acc_valid, vandq_u8(valid0, valid1));
        input = &input[32..];
    }

    if input.len() >= 16 {
        // SAFETY: `input.len() >= 16` so the pointer is valid for 16 reads.
        let v = unsafe { vld1q_u8(input.as_ptr()) };
        acc_valid = vandq_u8(acc_valid, check_chunk(v, c_0, c_9, c_20, c_a, c_5));
        input = &input[16..];
    }

    if !input.is_empty() {
        // SAFETY: 1..=15 bytes remain, so the low halves cover the input.
        let (a, b) = unsafe { load_ends(input.as_ptr(), input.len()) };
        let chunk = vcombine_u8(vget_low_u8(a), vget_low_u8(b));
        acc_valid = vandq_u8(acc_valid, check_chunk(chunk, c_0, c_9, c_20, c_a, c_5));
    }
    // Invert the reduced validity mask to return zero for valid input.
    !vminvq_u8(acc_valid)
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
#[doc(hidden)]
pub fn check_inner(input: &[u8]) -> u8 {
    // SAFETY: `neon` module is gated on `target_feature = "neon"`.
    unsafe { check_inner_neon(input) }
}

/// Check that every input byte is a hex digit, without early exit.
pub fn check(input: &[u8]) -> bool {
    check_inner(input) == 0
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::backend::test_support::exercise_backend;

    #[test]
    fn neon_matches_scalar_oracle() {
        exercise_backend(
            |input, output| unsafe { encode(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), false) },
            |input, output| unsafe { encode(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), true) },
            |input, output| unsafe {
                decode(input.as_ptr(), output.as_mut_ptr().cast(), output.len())
                    .map_err(|_| crate::error::Error::InvalidEncoding)
            },
            check,
        );
    }
}
