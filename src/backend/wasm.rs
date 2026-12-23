//! WASM SIMD128 hex backend.
//!
//! Uses the stable `core::arch::wasm32` SIMD128 intrinsics (available since
//! Rust 1.54) to encode, decode, and validate hex strings 16 bytes at a time.
//!
//! # Encoding algorithm
//!
//! Each 16-byte input chunk is split into high and low nibbles, looked up
//! through a hex LUT via `u8x16_swizzle`, and interleaved with
//! `u8x16_shuffle` to produce 32 hex ASCII bytes. All three kernels use
//! bounded prefix and suffix loads for the final partial chunk.
//!
//! # Decoding algorithm
//!
//! Uses a branchless variant of the Mula–Langdale nibble-decode approach:
//! two parallel paths (digit and alpha) produce candidate nibble values,
//! merged via `u8x16_min`. OR the nibble vectors before packing and test
//! their upper four bits once at exit. This detects invalid bytes anywhere
//! in the input without short-circuiting. For two vectors, deinterleave
//! even and odd positions before packing. For 1..=8 output bytes, decode
//! a single vector and narrow each 16-bit lane to one byte.
//!
//! # Validation (`check`)
//!
//! Uses an unsigned-wrap digit check `(v - '0') <= 9` and a case-folded letter
//! check `((v | 0x20) - 'a') <= 5`, AND-accumulated across 16-byte chunks and
//! reduced once at exit with `u8x16_all_true`.

use super::InvalidEncoding;
use core::arch::wasm32::*;

#[inline(always)]
fn hex_lut(upper: bool) -> v128 {
    let table = if upper {
        *b"0123456789ABCDEF"
    } else {
        *b"0123456789abcdef"
    };
    // SAFETY: `table` is a 16-byte array; reading it as v128 is valid.
    unsafe { v128_load(table.as_ptr().cast()) }
}

/// Repeat the first and last blocks of the tail in separate vectors.
/// For the largest power of two `w <= n`, we have `n < 2*w`, so the blocks
/// cover every input byte. Repeating bytes preserves the validity check.
///
/// # Safety
///
/// `src` must be readable for `n` bytes, with `1 <= n < 32`.
#[inline(always)]
unsafe fn load_ends(src: *const u8, n: usize) -> (v128, v128) {
    debug_assert!((1..32).contains(&n));
    // SAFETY: Both unaligned loads are within src[..n]. The last ends at src + n.
    unsafe {
        if n >= 16 {
            (v128_load(src.cast()), v128_load(src.add(n - 16).cast()))
        } else if n >= 8 {
            (v128_load64_splat(src.cast()), v128_load64_splat(src.add(n - 8).cast()))
        } else if n >= 4 {
            (v128_load32_splat(src.cast()), v128_load32_splat(src.add(n - 4).cast()))
        } else if n >= 2 {
            (v128_load16_splat(src.cast()), v128_load16_splat(src.add(n - 2).cast()))
        } else {
            let byte = v128_load8_splat(src);
            (byte, byte)
        }
    }
}

/// Encode `input` bytes as hex into `output`, using SIMD128 for 16-byte chunks.
///
/// After return every element of `dst[..byte_len * 2]` is initialised
/// with a valid hex ASCII byte.
///
/// # Safety
///
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len * 2` bytes.
/// - The `src[..byte_len]` and `dst[..byte_len * 2]` regions must not overlap.
pub unsafe fn encode(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize, upper: bool) {
    let lut = hex_lut(upper);
    let mask_lo = u8x16_splat(0x0f);
    let encode_chunk = |chunk| {
        // Split each byte into high and low nibbles.
        let lo_nibbles = v128_and(chunk, mask_lo);
        let hi_nibbles = u8x16_shr(chunk, 4);

        // LUT lookup: nibble → ASCII hex character.
        let lo_ascii = u8x16_swizzle(lut, lo_nibbles);
        let hi_ascii = u8x16_swizzle(lut, hi_nibbles);

        // Interleave: for each byte position k, output[2k] = hi_ascii[k],
        // output[2k+1] = lo_ascii[k].
        let out0 = u8x16_shuffle::<0, 16, 1, 17, 2, 18, 3, 19, 4, 20, 5, 21, 6, 22, 7, 23>(hi_ascii, lo_ascii);
        let out1 = u8x16_shuffle::<8, 24, 9, 25, 10, 26, 11, 27, 12, 28, 13, 29, 14, 30, 15, 31>(hi_ascii, lo_ascii);

        (out0, out1)
    };

    while byte_len >= 16 {
        // SAFETY: A full chunk has 16 readable bytes and 32 writable bytes.
        unsafe {
            let (out0, out1) = encode_chunk(v128_load(src.cast()));
            v128_store(dst.cast(), out0);
            v128_store(dst.add(16).cast(), out1);

            src = src.add(16);
            dst = dst.add(32);
        }
        byte_len -= 16;
    }

    if byte_len > 0 {
        // SAFETY: 1..=15 bytes remain. Each 8-byte half contains a repeated
        // block of w input bytes. Write 2*w bytes at each end of the output.
        // The two stores agree where they overlap.
        unsafe {
            let (first, last) = load_ends(src, byte_len);
            let (prefix, suffix) = encode_chunk(u64x2_shuffle::<0, 2>(first, last));
            let end = dst.add(byte_len * 2);
            if byte_len >= 8 {
                v128_store(dst.cast(), prefix);
                v128_store(end.sub(16).cast(), suffix);
            } else if byte_len >= 4 {
                v128_store64_lane::<0>(prefix, dst.cast());
                v128_store64_lane::<0>(suffix, end.sub(8).cast());
            } else if byte_len >= 2 {
                v128_store32_lane::<0>(prefix, dst.cast());
                v128_store32_lane::<0>(suffix, end.sub(4).cast());
            } else {
                v128_store16_lane::<0>(prefix, dst.cast());
            }
        }
    }
}

/// Decode hex-encoded `input` into `output`, using SIMD128 for 32-byte chunks.
///
/// Processes all chunks without short-circuiting on invalid input (constant-time),
/// accumulating errors across the entire input before returning.
///
/// # Safety
///
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
pub unsafe fn decode(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize) -> Result<(), InvalidEncoding> {
    let mut acc_check = u8x16_splat(0);
    let mut decode_chunk = |first, last| {
        let nibbles0 = decode_nibbles(first);
        let nibbles1 = decode_nibbles(last);
        // An invalid nibble has a bit set above bit 3. OR preserves those
        // bits even when a later iteration has a valid value in that lane.
        acc_check = v128_or(acc_check, v128_or(nibbles0, nibbles1));

        // Pack nibbles: deinterleave even (hi) and odd (lo) positions from the
        // two 16-byte nibble vectors, then combine with shift + OR.
        let hi = u8x16_shuffle::<0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30>(nibbles0, nibbles1);
        let lo = u8x16_shuffle::<1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31>(nibbles0, nibbles1);
        v128_or(u8x16_shl(hi, 4), lo)
    };

    while byte_len >= 16 {
        // SAFETY: A full chunk has 32 readable bytes and 16 writable bytes.
        unsafe {
            let packed = decode_chunk(v128_load(src.cast()), v128_load(src.add(16).cast()));
            v128_store(dst.cast(), packed);
            src = src.add(32);
            dst = dst.add(16);
        }
        byte_len -= 16;
    }

    if byte_len > 8 {
        // SAFETY: 18..=30 characters remain. Both loads and stores are in
        // bounds, and the partially overlapping stores agree.
        unsafe {
            let (a, b) = load_ends(src, 2 * byte_len);
            let packed = decode_chunk(a, b);
            v128_store64_lane::<0>(packed, dst.cast());
            v128_store64_lane::<1>(packed, dst.add(byte_len - 8).cast());
        }
    } else if byte_len > 0 {
        // SAFETY: for 8 output bytes, read exactly 16 characters. For
        // 1..=7, each block from load_ends fits in 8 bytes and starts on
        // a hex pair. Keep the prefix and suffix in separate 64-bit halves.
        unsafe {
            let input = if byte_len == 8 {
                v128_load(src.cast())
            } else {
                let (a, b) = load_ends(src, 2 * byte_len);
                u64x2_shuffle::<0, 2>(a, b)
            };
            let nibbles = decode_nibbles(input);
            acc_check = v128_or(acc_check, nibbles);

            // The high digit is the low byte of each little-endian word.
            // Any invalid bits are already recorded in acc_check.
            let hi = v128_and(u16x8_shl(nibbles, 4), u16x8_splat(0xF0));
            let words = v128_or(hi, u16x8_shr(nibbles, 8));
            let packed = u8x16_narrow_i16x8(words, words);

            // Only the low 8 bytes are needed. For shorter inputs the
            // suffix starts at byte 4. Both stores fit and agree on overlap.
            let end = dst.add(byte_len);
            if byte_len == 8 {
                v128_store64_lane::<0>(packed, dst.cast());
            } else if byte_len >= 4 {
                v128_store32_lane::<0>(packed, dst.cast());
                v128_store32_lane::<1>(packed, end.sub(4).cast());
            } else if byte_len >= 2 {
                v128_store16_lane::<0>(packed, dst.cast());
                v128_store16_lane::<2>(packed, end.sub(2).cast());
            } else {
                v128_store8_lane::<0>(packed, dst);
            }
        }
    }

    if v128_any_true(v128_and(acc_check, u8x16_splat(0xF0))) {
        return Err(InvalidEncoding);
    }
    Ok(())
}

/// Map hex characters to 0..=15 and all other bytes to values >= 16.
#[inline(always)]
fn decode_nibbles(v: v128) -> v128 {
    let shifted = u8x16_add(v, u8x16_splat(0xC6));
    let digit = u8x16_sub(u8x16_sub_sat(shifted, u8x16_splat(6)), u8x16_splat(0xF0));
    let upper = v128_and(v, u8x16_splat(0xDF));
    let alpha = u8x16_add_sat(u8x16_sub(upper, u8x16_splat(b'A')), u8x16_splat(10));
    u8x16_min(digit, alpha)
}

/// Check if every byte in `input` is a valid hex ASCII character, using SIMD128
/// for 16-byte chunks.
///
/// Processes all chunks without short-circuiting (constant-time).
/// Returns `true` iff all bytes are in `[0-9a-fA-F]`.
pub fn check(mut input: &[u8]) -> bool {
    let c_0 = u8x16_splat(b'0');
    let c_9 = u8x16_splat(9);
    let c_20 = u8x16_splat(0x20);
    let c_a = u8x16_splat(b'a');
    let c_5 = u8x16_splat(5);
    let mut acc_valid = u8x16_splat(0xFF);

    let mut check_chunk = |v| {
        let is_digit = u8x16_le(u8x16_sub(v, c_0), c_9);
        let is_letter = u8x16_le(u8x16_sub(v128_or(v, c_20), c_a), c_5);
        let is_hex = v128_or(is_digit, is_letter);
        acc_valid = v128_and(acc_valid, is_hex);
    };

    while input.len() >= 16 {
        // SAFETY: At least 16 readable bytes remain.
        check_chunk(unsafe { v128_load(input.as_ptr().cast()) });
        input = &input[16..];
    }
    if !input.is_empty() {
        // SAFETY: The remaining slice has 1..=15 bytes. Each block fits in 8 bytes.
        let (first, last) = unsafe { load_ends(input.as_ptr(), input.len()) };
        check_chunk(u64x2_shuffle::<0, 2>(first, last));
    }
    u8x16_all_true(acc_valid)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::backend::test_support::exercise_backend;

    #[test]
    fn wasm_matches_scalar_oracle() {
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
