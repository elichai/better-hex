//! x86 SSSE3 / AVX2 / AVX-512 hex backend.
//!
//! # Encoding
//!
//! Uses the `pshufb` (`_mm_shuffle_epi8`) instruction as a parallel 4-bit LUT
//! lookup. A 16-byte register holds the hex alphabet (`0-9a-f` or `0-9A-F`),
//! and nibbles extracted from input bytes serve as shuffle indices.
//!
//! **SSSE3 path** — processes 16 input bytes → 32 hex chars per iteration:
//! 1. Load a 16-byte chunk.
//! 2. Split each byte into high nibble (`>> 4 & 0x0F`) and low nibble (`& 0x0F`).
//! 3. `pshufb(lut, nibble)` maps each nibble to its hex character.
//! 4. `punpcklbw` / `punpckhbw` interleave high-then-low for correct ordering.
//! 5. Store 32 bytes.
//!
//! **AVX2 path** — processes 32 input bytes → 64 hex chars per iteration, same
//! algorithm but 256-bit. One `vpermq` on the input arranges the bytes so
//! the lane-local unpacks produce two consecutive output vectors.
//!
//! **AVX-512 VBMI path** — processes 64 input bytes → 128 hex chars per
//! iteration, using `vpermi2b` (`_mm512_permutex2var_epi8`) to interleave
//! high/low nibbles across lanes in one instruction per output register.
//!
//! # Decoding (Lemire 2023)
//!
//! Based on Daniel Lemire's SIMD hex decoding described in:
//! <https://lemire.me/blog/2023/12/22/fast-hexadecimal-decoding/>
//!
//! The key insight is to subtract 1 from each byte, then use the high nibble
//! of the result as a hash key into two `pshufb` lookup tables:
//!
//! - **`delta_check`**: adds a bias such that valid hex chars end up with
//!   MSB clear, invalid chars get MSB set → `pmovmskb` detects errors.
//! - **`delta_rebase`**: adds a bias that converts the char directly to its
//!   nibble value (0–15).
//!
//! After validation, `pmaddubsw` with `{1, 16}` packs adjacent nibble pairs
//! into bytes, and `packuswb` (SSSE3/AVX2) or `vpmovwb` (AVX-512BW) compresses
//! 16-bit words back to bytes.
//!
//! # Error accumulation strategy
//!
//! SSSE3 and AVX2 use `pmovmskb` to collect sign bits into a scalar
//! accumulator in the loop. AVX-512BW combines two check vectors and the
//! running vector with a three-way OR, then extracts the sign bits once
//! after the loop. Only the presence of an invalid byte matters, so checks
//! from different chunks can share a lane.
//!
//! # Check
//!
//! Reuses the Lemire `delta_check` validation table from the decode path:
//! for each chunk, compute the check value and verify `pmovmskb == 0`
//! (all MSBs clear means all chars valid). The final 1–15 bytes use
//! bounded loads from the start and end of the remainder.

#[cfg(target_arch = "x86")]
use core::arch::x86::*;
#[cfg(target_arch = "x86_64")]
use core::arch::x86_64::*;

use super::InvalidEncoding;

#[inline(always)]
unsafe fn hex_lut(upper: bool) -> __m128i {
    let table: &[u8; 16] = if upper {
        b"0123456789ABCDEF"
    } else {
        b"0123456789abcdef"
    };
    // SAFETY: `table` is a 16-byte constant; caller guarantees SSE2/SSSE3.
    unsafe { _mm_loadu_si128(table.as_ptr().cast()) }
}

/// Repeat the first and last `w` bytes of the tail in separate 64-bit halves.
/// Choose the largest power of two `w <= n`. Then `n < 2*w`, so the two loads
/// cover the whole tail. Repeating real bytes preserves the validity check.
///
/// # Safety
///
/// Requires SSSE3 and a readable `src[..n]` with `1 <= n <= 15`.
#[inline(always)]
unsafe fn load_ends(src: *const u8, n: usize) -> __m128i {
    debug_assert!((1..16).contains(&n));
    // SAFETY: each block has width <= n and the second ends exactly at src + n.
    unsafe {
        if n >= 8 {
            let a = _mm_loadl_epi64(src.cast());
            let b = _mm_loadl_epi64(src.add(n - 8).cast());
            _mm_unpacklo_epi64(a, b)
        } else if n >= 4 {
            let a = _mm_set1_epi32(src.cast::<i32>().read_unaligned());
            let b = _mm_set1_epi32(src.add(n - 4).cast::<i32>().read_unaligned());
            _mm_unpacklo_epi64(a, b)
        } else if n >= 2 {
            let a = _mm_set1_epi16(src.cast::<i16>().read_unaligned());
            let b = _mm_set1_epi16(src.add(n - 2).cast::<i16>().read_unaligned());
            _mm_unpacklo_epi64(a, b)
        } else {
            _mm_set1_epi8(src.read() as i8)
        }
    }
}

/// Hex-encode `input` into `output` using SSSE3 `pshufb` for the hot loop.
///
/// Processes 16 input bytes (→ 32 hex chars) per iteration, using a final
/// pair of bounded loads for any remaining bytes.
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len * 2` bytes.
/// - The `src[..byte_len]` and `dst[..byte_len * 2]` regions must not overlap.
#[inline(always)]
unsafe fn encode_ssse3_inner(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize, upper: bool) {
    // SAFETY: all intrinsics below require SSSE3, guaranteed by #[target_feature].
    // Pointer arithmetic stays within the bounds guaranteed by the caller.
    unsafe {
        let lut = hex_lut(upper);
        let mask_lo = _mm_set1_epi8(0x0F);
        let encode_chunk = |chunk| {
            let lo = _mm_shuffle_epi8(lut, _mm_and_si128(chunk, mask_lo));
            let hi = _mm_shuffle_epi8(lut, _mm_and_si128(_mm_srli_epi16(chunk, 4), mask_lo));
            // Interleave each pair with the high nibble first.
            (_mm_unpacklo_epi8(hi, lo), _mm_unpackhi_epi8(hi, lo))
        };

        while byte_len >= 16 {
            let (out0, out1) = encode_chunk(_mm_loadu_si128(src.cast()));
            _mm_storeu_si128(dst.cast(), out0);
            _mm_storeu_si128(dst.add(16).cast(), out1);

            src = src.add(16);
            dst = dst.add(32);
            byte_len -= 16;
        }

        // Each half covers w input bytes, where w is the largest power
        // of two <= byte_len. Write 2*w bytes at either end of the output.
        // Both stores encode the same bytes wherever they overlap.
        if byte_len > 0 {
            let (a, b) = encode_chunk(load_ends(src, byte_len));
            let end = dst.add(2 * byte_len);
            if byte_len >= 8 {
                _mm_storeu_si128(dst.cast(), a);
                _mm_storeu_si128(end.sub(16).cast(), b);
            } else if byte_len >= 4 {
                _mm_storel_epi64(dst.cast(), a);
                _mm_storel_epi64(end.sub(8).cast(), b);
            } else if byte_len >= 2 {
                _mm_storeu_si32(dst, a);
                _mm_storeu_si32(end.sub(4), b);
            } else {
                _mm_storeu_si16(dst, a);
            }
        }
    }
}

/// Thin wrapper around [`encode_ssse3_inner`]; see that function for details.
///
/// # Safety
///
/// Same as [`encode_ssse3_inner`].
#[target_feature(enable = "ssse3")]
pub unsafe fn encode_ssse3(src: *const u8, dst: *mut u8, byte_len: usize, upper: bool) {
    unsafe { encode_ssse3_inner(src, dst, byte_len, upper) }
}

/// Hex-encode `input` into `output` using AVX2 for the hot loop.
///
/// Processes 32 input bytes (→ 64 hex chars) per iteration, then falls
/// through to [`encode_ssse3_inner`] for the remaining 1–31 bytes.
///
/// The unpacks operate within 128-bit lanes. Permute the four input
/// qwords to `[0, 2 | 1, 3]` first. The low unpack then emits the hex for
/// qwords 0 and 1, and the high unpack emits the hex for 2 and 3.
///
/// # Safety
///
/// - The CPU must support AVX2 (caller must have `#[target_feature(enable = "avx2")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len * 2` bytes.
/// - The `src[..byte_len]` and `dst[..byte_len * 2]` regions must not overlap.
#[inline(always)]
unsafe fn encode_avx2_inner(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize, upper: bool) {
    // SAFETY: all intrinsics below require AVX2, guaranteed by #[target_feature].
    unsafe {
        if byte_len >= 32 {
            let lut = _mm256_broadcastsi128_si256(hex_lut(upper));
            let mask_lo = _mm256_set1_epi8(0x0F);

            while byte_len >= 32 {
                let chunk = _mm256_permute4x64_epi64::<0xD8>(_mm256_loadu_si256(src.cast()));

                // Split nibbles.
                let lo = _mm256_and_si256(chunk, mask_lo);
                let hi = _mm256_and_si256(_mm256_srli_epi16(chunk, 4), mask_lo);

                // LUT lookup.
                let hex_lo = _mm256_shuffle_epi8(lut, lo);
                let hex_hi = _mm256_shuffle_epi8(lut, hi);

                // Interleave within lanes.
                let out0 = _mm256_unpacklo_epi8(hex_hi, hex_lo);
                let out1 = _mm256_unpackhi_epi8(hex_hi, hex_lo);

                // Store 64 bytes (two __m256i).
                _mm256_storeu_si256(dst.cast(), out0);
                _mm256_storeu_si256(dst.add(32).cast(), out1);

                src = src.add(32);
                dst = dst.add(64);
                byte_len -= 32;
            }
        }

        // Tail: fall through to SSSE3 for the remaining 1–31 bytes.
        if byte_len > 0 {
            encode_ssse3_inner(src, dst, byte_len, upper);
        }
    }
}

/// Thin wrapper around [`encode_avx2_inner`]; see that function for details.
///
/// # Safety
///
/// Same as [`encode_avx2_inner`].
#[target_feature(enable = "avx2")]
pub unsafe fn encode_avx2(src: *const u8, dst: *mut u8, byte_len: usize, upper: bool) {
    unsafe { encode_avx2_inner(src, dst, byte_len, upper) }
}

/// Build the `delta_check` table for the Lemire SSSE3 hex-decode algorithm.
///
/// Given a byte `v` from the hex input, we compute `vm1 = v - 1` and use
/// `(vm1 >> 4) & 0x0F` as a hash key into this table. Adding the looked-up
/// delta to `vm1` yields a value whose MSB is clear for valid hex characters
/// and set for invalid ones.
///
/// The table entries are derived by analyzing which `vm1 >> 4` buckets the
/// valid hex ranges hash into after the subtract-one step. The digits
/// straddle two buckets — `'0'` (vm1 = 0x2F) lands in bucket 2 alone,
/// while `'1'`–`'9'` (vm1 = 0x30..0x38) all share bucket 3. Uppercase
/// `'A'`–`'F'` (vm1 = 0x40..0x45) go to bucket 4 and lowercase `'a'`–`'f'`
/// (vm1 = 0x60..0x65) to bucket 6 — four occupied buckets total. The
/// constants are then chosen so that the valid chars in each bucket end
/// up MSB-clear (signed i8 non-negative) and every other byte that hashes
/// into those buckets ends up MSB-set.
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
#[inline(always)]
unsafe fn decode_delta_check_128() -> __m128i {
    // SAFETY: caller guarantees SSSE3.
    unsafe {
        _mm_setr_epi8(
            -16,  // hash 0 — no valid char hashes here
            -32,  // hash 1 — no valid char hashes here
            -47,  // hash 2 — digit '0' alone (vm1 = 0x2F)
            71,   // hash 3 — digits '1'-'9' (vm1 = 0x30..0x38)
            58,   // hash 4 — uppercase 'A'-'F' (vm1 = 0x40..0x45)
            -96,  // hash 5 — no valid char hashes here
            26,   // hash 6 — lowercase 'a'-'f' (vm1 = 0x60..0x65)
            -128, // hash 7 — no valid char hashes here
            // Hashes 8-15 receive bytes with vm1 high nibble >= 8 (i.e.
            // input bytes >= 0x81, all invalid). Entry 0 leaves `check = vm1`,
            // whose MSB is already set there — rejection is automatic.
            0, 0, 0, 0, 0, 0, 0, 0,
        )
    }
}

/// Build the `delta_rebase` table for the Lemire SSSE3 hex-decode algorithm.
///
/// After the same hashing step as [`decode_delta_check_128`], adding this
/// table's value to `vm1` yields the actual nibble value (0–15) for valid
/// hex characters.
///
/// - Digits `'0'-'9'`: `vm1` is `0x2F..0x38`, we need result `0..9`,
///   so delta = `-(0x30 - 1)` = `-47` = `-48 + 1`. Because `vm1 >> 4`
///   straddles two values here, the same delta is written into both
///   bucket 2 (digit `'0'` alone) and bucket 3 (digits `'1'`–`'9'`).
/// - Uppercase `'A'-'F'`: `vm1` is `0x40..0x45`, we need `10..15`,
///   so delta = `-(0x41 - 1) + 10` = `-54` = `-55 + 1`.
/// - Lowercase `'a'-'f'`: `vm1` is `0x60..0x65`, we need `10..15`,
///   so delta = `-(0x61 - 1) + 10` = `-86` = `-87 + 1`.
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
#[inline(always)]
unsafe fn decode_delta_rebase_128() -> __m128i {
    // SAFETY: caller guarantees SSSE3.
    unsafe {
        _mm_setr_epi8(
            0,
            0,
            -48 + 1, // hash 2: digit '0' alone (vm1 = 0x2F)
            -48 + 1, // hash 3: digits '1'-'9' (vm1 = 0x30..0x38)
            -55 + 1, // hash 4: uppercase 'A'-'F'
            0,
            -87 + 1, // hash 6: lowercase 'a'-'f'
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
        )
    }
}

/// Decode a single 128-bit register (16 hex chars → 8 output bytes) using
/// the Lemire algorithm. Returns `(packed16, check_vector)` where `packed16`
/// holds 8 valid `i16` values (one per output byte) ready to be packed by
/// `_mm_packus_epi16`.
///
/// The `check_vector` has MSB set in each lane where the input byte was
/// invalid. Callers should OR multiple check vectors together and do a
/// single `_mm_movemask_epi8` at the end — this halves the number of
/// horizontal-reduce operations per iteration.
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
#[inline(always)]
unsafe fn decode_chunk_128(
    chunk: __m128i,
    delta_check: __m128i,
    delta_rebase: __m128i,
    one: __m128i,
    mask_hi: __m128i,
    weights: __m128i,
) -> (__m128i, __m128i) {
    // SAFETY: caller guarantees SSSE3.
    unsafe {
        let vm1 = _mm_sub_epi8(chunk, one);
        let hash_key = _mm_and_si128(_mm_srli_epi16(vm1, 4), mask_hi);

        // check has MSB set for invalid bytes.
        let check = _mm_add_epi8(vm1, _mm_shuffle_epi8(delta_check, hash_key));
        let nibbles = _mm_add_epi8(vm1, _mm_shuffle_epi8(delta_rebase, hash_key));

        // Pack nibble pairs: hi*16 + lo via pmaddubsw (8 valid i16 lanes).
        let packed16 = _mm_maddubs_epi16(nibbles, weights);

        (packed16, check)
    }
}

/// Hex-decode `input` into `output` using SSSE3.
///
/// Processes 32 hex chars (two `__m128i` loads → 16 output bytes) per
/// iteration, then handles 8 output bytes at a time and a final 1–7 bytes.
/// Accumulates error bits across all chunks without branching on validity
/// (constant-time), then returns an error if any invalid byte was detected.
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[inline(always)]
unsafe fn decode_ssse3_impl(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize) -> u32 {
    // SAFETY: all intrinsics below require SSSE3, guaranteed by #[target_feature].
    unsafe {
        let mut err_accum = 0u32;

        let delta_check = decode_delta_check_128();
        let delta_rebase = decode_delta_rebase_128();
        let one = _mm_set1_epi8(1);
        let mask_hi = _mm_set1_epi8(0x0F);
        let weights = _mm_set1_epi16(0x0110);

        // SSSE3: 16 output bytes per iteration (32 hex chars).
        while byte_len >= 16 {
            let chunk0 = _mm_loadu_si128(src.cast());
            let chunk1 = _mm_loadu_si128(src.add(16).cast());

            let (packed16_0, check0) = decode_chunk_128(chunk0, delta_check, delta_rebase, one, mask_hi, weights);
            let (packed16_1, check1) = decode_chunk_128(chunk1, delta_check, delta_rebase, one, mask_hi, weights);

            let combined_check = _mm_or_si128(check0, check1);
            err_accum |= _mm_movemask_epi8(combined_check) as u32;

            // Pack both 8-byte halves in one `packuswb` and store 16 bytes directly.
            let packed = _mm_packus_epi16(packed16_0, packed16_1);
            _mm_storeu_si128(dst.cast(), packed);

            src = src.add(32);
            dst = dst.add(16);
            byte_len -= 16;
        }

        // Remaining 8–15 output bytes: decode 8 bytes (16 hex chars) in one chunk.
        if byte_len >= 8 {
            let chunk = _mm_loadu_si128(src.cast());
            let (packed16, check) = decode_chunk_128(chunk, delta_check, delta_rebase, one, mask_hi, weights);
            err_accum |= _mm_movemask_epi8(check) as u32;
            let packed = _mm_packus_epi16(packed16, packed16);
            _mm_storel_epi64(dst.cast(), packed);

            src = src.add(16);
            dst = dst.add(8);
            byte_len -= 8;
        }

        if byte_len > 0 {
            // The remaining input has 2..=14 characters. Each half of
            // the vector begins at a pair boundary. Check all lanes,
            // including repeats, and store only the actual output bytes.
            let chunk = load_ends(src, 2 * byte_len);
            let (words, check) = decode_chunk_128(chunk, delta_check, delta_rebase, one, mask_hi, weights);
            err_accum |= _mm_movemask_epi8(check) as u32;
            let packed = _mm_packus_epi16(words, words);
            // Each 64-bit half yields four bytes. Store only w/2 at each
            // end of the output. Overlapping pairs decode identically.
            let suffix = _mm_srli_si128::<4>(packed);
            if byte_len >= 4 {
                _mm_storeu_si32(dst, packed);
                _mm_storeu_si32(dst.add(byte_len - 4), suffix);
            } else if byte_len >= 2 {
                _mm_storeu_si16(dst, packed);
                _mm_storeu_si16(dst.add(byte_len - 2), suffix);
            } else {
                dst.write(_mm_cvtsi128_si32(packed) as u8);
            }
        }

        err_accum
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// - The CPU must support SSSE3.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "ssse3")]
#[doc(hidden)]
pub unsafe fn decode_ssse3_inner(src: *const u8, dst: *mut u8, byte_len: usize) -> u32 {
    // SAFETY: caller guarantees SSSE3 and pointer validity.
    unsafe { decode_ssse3_impl(src, dst, byte_len) }
}

/// Hex-decode `input` into `output` using SSSE3.
///
/// Processes all chunks without short-circuiting on invalid input.
/// Returns `Err(InvalidEncoding)` if any byte was invalid.
///
/// # Safety
///
/// - The CPU must support SSSE3.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[target_feature(enable = "ssse3")]
pub unsafe fn decode_ssse3(src: *const u8, dst: *mut u8, byte_len: usize) -> Result<(), InvalidEncoding> {
    // SAFETY: caller guarantees SSSE3 and pointer validity.
    if unsafe { decode_ssse3_impl(src, dst, byte_len) } != 0 {
        Err(InvalidEncoding)
    } else {
        Ok(())
    }
}

/// Decode a single 256-bit register (32 hex chars → 16 output bytes) using
/// the Lemire algorithm, AVX2 variant.
///
/// Returns `(packed16, check_vector)` where `packed16` holds 16 valid i16
/// values (one per output byte) ready to be packed and stored by the caller;
/// `check` has MSB set per invalid input byte.
///
/// The `vpackuswb` + `vpermq` lane fixup is hoisted to the caller so two
/// chunks' worth of `packed16` can be packed together with one `vpackuswb`
/// (using both source operands meaningfully, instead of the wasteful
/// self-pairing `pack(p, p)` form), fixed up with one `vpermq`, and stored
/// as one 256-bit store. This halves the cross-lane fixup count and the
/// store-port pressure per output 32-byte block.
///
/// # Safety
///
/// - The CPU must support AVX2 (caller must have `#[target_feature(enable = "avx2")]`).
#[inline(always)]
unsafe fn decode_chunk_256(
    chunk: __m256i,
    delta_check: __m256i,
    delta_rebase: __m256i,
    one: __m256i,
    mask_hi: __m256i,
    weights: __m256i,
) -> (__m256i, __m256i) {
    // SAFETY: caller guarantees AVX2.
    unsafe {
        let vm1 = _mm256_sub_epi8(chunk, one);
        let hash_key = _mm256_and_si256(_mm256_srli_epi16(vm1, 4), mask_hi);

        let check = _mm256_add_epi8(vm1, _mm256_shuffle_epi8(delta_check, hash_key));
        let nibbles = _mm256_add_epi8(vm1, _mm256_shuffle_epi8(delta_rebase, hash_key));

        let packed16 = _mm256_maddubs_epi16(nibbles, weights);

        (packed16, check)
    }
}

/// Hex-decode `input` into `output` using AVX2.
///
/// Processes 64 hex chars (two `__m256i` loads → 32 output bytes) per
/// iteration, then one more vector if at least 32 hex chars remain.
/// Accumulates error bits across all chunks without branching on validity
/// (constant-time).
///
/// # Safety
///
/// - The CPU must support AVX2 (caller must have `#[target_feature(enable = "avx2")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[inline(always)]
unsafe fn decode_avx2_impl(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize) -> u32 {
    // SAFETY: all intrinsics below require AVX2 (implies SSSE3),
    // guaranteed by #[target_feature].
    unsafe {
        let mut err_accum = 0u32;

        let delta_check = _mm256_broadcastsi128_si256(decode_delta_check_128());
        let delta_rebase = _mm256_broadcastsi128_si256(decode_delta_rebase_128());
        let one = _mm256_set1_epi8(1);
        let mask_hi = _mm256_set1_epi8(0x0F);
        let weights = _mm256_set1_epi16(0x0110);

        // AVX2: 32 output bytes per iteration (64 hex chars).
        while byte_len >= 32 {
            let chunk0 = _mm256_loadu_si256(src.cast());
            let chunk1 = _mm256_loadu_si256(src.add(32).cast());

            let (packed16_0, check0) = decode_chunk_256(chunk0, delta_check, delta_rebase, one, mask_hi, weights);
            let (packed16_1, check1) = decode_chunk_256(chunk1, delta_check, delta_rebase, one, mask_hi, weights);

            let combined_check = _mm256_or_si256(check0, check1);
            err_accum |= _mm256_movemask_epi8(combined_check) as u32;

            // Combine two chunks' packed16 into one full 32-byte output:
            //   packus(p0, p1) lane 0: [pack(p0_lane0), pack(p1_lane0)] = [c0_lo_8b, c1_lo_8b]
            //   packus(p0, p1) lane 1: [pack(p0_lane1), pack(p1_lane1)] = [c0_hi_8b, c1_hi_8b]
            //   permute4x64(combined, 0b_11_01_10_00): qwords (0, 2, 1, 3) →
            //     [c0_lo_8b, c0_hi_8b, c1_lo_8b, c1_hi_8b] = c0 (16B) followed by c1 (16B).
            let combined = _mm256_packus_epi16(packed16_0, packed16_1);
            let result = _mm256_permute4x64_epi64(combined, 0b_11_01_10_00);
            _mm256_storeu_si256(dst.cast(), result);

            src = src.add(64);
            dst = dst.add(32);
            byte_len -= 32;
        }

        // Keep exact multiples of 64 hex chars out of the tail paths.
        if byte_len == 0 {
            return err_accum;
        }

        // Decode one unpaired vector (32 hex chars). Pack its low and
        // high lanes in order into a single 16-byte store.
        if byte_len >= 16 {
            let chunk = _mm256_loadu_si256(src.cast());
            let (words, check) = decode_chunk_256(chunk, delta_check, delta_rebase, one, mask_hi, weights);
            err_accum |= _mm256_movemask_epi8(check) as u32;
            let packed = _mm_packus_epi16(_mm256_castsi256_si128(words), _mm256_extracti128_si256::<1>(words));
            _mm_storeu_si128(dst.cast(), packed);

            src = src.add(32);
            dst = dst.add(16);
            byte_len -= 16;
        }

        // Tail: fall through to SSSE3.
        if byte_len > 0 {
            err_accum |= decode_ssse3_impl(src, dst, byte_len);
        }

        err_accum
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// - The CPU must support AVX2.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "avx2")]
#[doc(hidden)]
pub unsafe fn decode_avx2_inner(src: *const u8, dst: *mut u8, byte_len: usize) -> u32 {
    // SAFETY: caller guarantees AVX2 and pointer validity.
    unsafe { decode_avx2_impl(src, dst, byte_len) }
}

/// Hex-decode `input` into `output` using AVX2.
///
/// Processes all chunks without short-circuiting on invalid input.
/// Falls through to [`decode_ssse3`] for the tail.
/// Returns `Err(InvalidEncoding)` if any byte was invalid.
///
/// # Safety
///
/// - The CPU must support AVX2.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[target_feature(enable = "avx2")]
pub unsafe fn decode_avx2(src: *const u8, dst: *mut u8, byte_len: usize) -> Result<(), InvalidEncoding> {
    // SAFETY: caller guarantees AVX2 and pointer validity.
    if unsafe { decode_avx2_impl(src, dst, byte_len) } != 0 {
        Err(InvalidEncoding)
    } else {
        Ok(())
    }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using SSSE3 SIMD.
///
/// Reuses the Lemire `delta_check` validation from the decode path: for
/// each 16-byte chunk, computes `vm1 + shuffle(delta_check, hash_key)` and
/// checks that `pmovmskb == 0` (all MSBs clear ⇒ all chars valid).
/// Uses bounded prefix and suffix loads for the sub-16-byte tail.
///
/// Accumulates validity across all chunks without early exit (constant-time).
///
/// # Safety
///
/// - The CPU must support SSSE3 (caller must have `#[target_feature(enable = "ssse3")]`).
#[inline(always)]
unsafe fn check_ssse3_impl(mut input: &[u8]) -> u32 {
    // SAFETY: all intrinsics below require SSSE3, guaranteed by #[target_feature].
    unsafe {
        let delta_check = decode_delta_check_128();
        let one = _mm_set1_epi8(1);
        let mask_hi = _mm_set1_epi8(0x0F);
        let mut err_accum: u32 = 0;

        let invalid_mask = |chunk| {
            let vm1 = _mm_sub_epi8(chunk, one);
            let hash_key = _mm_and_si128(_mm_srli_epi16(vm1, 4), mask_hi);
            let check = _mm_add_epi8(vm1, _mm_shuffle_epi8(delta_check, hash_key));
            _mm_movemask_epi8(check) as u32
        };

        while input.len() >= 16 {
            err_accum |= invalid_mask(_mm_loadu_si128(input.as_ptr().cast()));
            input = &input[16..];
        }
        if !input.is_empty() {
            err_accum |= invalid_mask(load_ends(input.as_ptr(), input.len()));
        }
        err_accum
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// Caller must ensure the CPU supports SSSE3.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "ssse3")]
#[doc(hidden)]
pub unsafe fn check_ssse3_inner(input: &[u8]) -> u32 {
    // SAFETY: caller guarantees SSSE3.
    unsafe { check_ssse3_impl(input) }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using SSSE3 SIMD.
///
/// Processes all chunks without short-circuiting on invalid input.
///
/// # Safety
///
/// Caller must ensure the CPU supports SSSE3.
#[target_feature(enable = "ssse3")]
pub unsafe fn check_ssse3(input: &[u8]) -> bool {
    // SAFETY: caller guarantees SSSE3.
    unsafe { check_ssse3_impl(input) == 0 }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using AVX2 SIMD.
///
/// OR the two 32-byte check vectors before extracting their sign bits.
/// Handle a single remaining vector, then use SSSE3 for the last 1–31 bytes.
///
/// Accumulates validity across all chunks without early exit (constant-time).
///
/// # Safety
///
/// - The CPU must support AVX2 (caller must have `#[target_feature(enable = "avx2")]`).
#[inline(always)]
unsafe fn check_avx2_impl(mut input: &[u8]) -> u32 {
    // SAFETY: all intrinsics below require AVX2, guaranteed by #[target_feature].
    unsafe {
        let delta_check = _mm256_broadcastsi128_si256(decode_delta_check_128());
        let one = _mm256_set1_epi8(1);
        let mask_hi = _mm256_set1_epi8(0x0F);
        let mut err_accum = 0u32;

        let check_chunk = |chunk| {
            let vm1 = _mm256_sub_epi8(chunk, one);
            let hash_key = _mm256_and_si256(_mm256_srli_epi16(vm1, 4), mask_hi);
            _mm256_add_epi8(vm1, _mm256_shuffle_epi8(delta_check, hash_key))
        };

        while input.len() >= 64 {
            let a = check_chunk(_mm256_loadu_si256(input.as_ptr().cast()));
            let b = check_chunk(_mm256_loadu_si256(input.as_ptr().add(32).cast()));
            err_accum |= _mm256_movemask_epi8(_mm256_or_si256(a, b)) as u32;
            input = &input[64..];
        }
        if input.len() >= 32 {
            let check = check_chunk(_mm256_loadu_si256(input.as_ptr().cast()));
            err_accum |= _mm256_movemask_epi8(check) as u32;
            input = &input[32..];
        }

        err_accum | check_ssse3_impl(input)
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// Caller must ensure the CPU supports AVX2.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "avx2")]
#[doc(hidden)]
pub unsafe fn check_avx2_inner(input: &[u8]) -> u32 {
    // SAFETY: caller guarantees AVX2.
    unsafe { check_avx2_impl(input) }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using AVX2 SIMD.
///
/// Processes all chunks without short-circuiting on invalid input.
///
/// # Safety
///
/// Caller must ensure the CPU supports AVX2.
#[target_feature(enable = "avx2")]
pub unsafe fn check_avx2(input: &[u8]) -> bool {
    // SAFETY: caller guarantees AVX2.
    unsafe { check_avx2_impl(input) == 0 }
}

/// Hex-encode `input` into `output` using AVX-512 VBMI for the hot loop.
///
/// Processes 64 input bytes (→ 128 hex chars) per iteration, then falls
/// through to [`encode_avx2_inner`] for the 32–63 byte middle range, and finally
/// down through SSSE3 for smaller tails.
///
/// ## Byte-level interleaving via `vpermi2b`
///
/// After the nibble-split and `vpshufb` LUT lookup, `hex_hi[i]` holds the
/// hex char for the high nibble of input byte `i`, and `hex_lo[i]` the low.
/// A single `_mm512_permutex2var_epi8` interleaves them into the correct
/// output order `[hex_hi[0], hex_lo[0], hex_hi[1], hex_lo[1], …]` — replacing
/// the `vpunpcklbw`/`vpunpckhbw` + two `vpermt2q` fixups needed without VBMI.
///
/// # Safety
///
/// - The CPU must support AVX-512BW + VBMI
///   (caller must have `#[target_feature(enable = "avx512bw,avx512vbmi")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len * 2` bytes.
/// - The `src[..byte_len]` and `dst[..byte_len * 2]` regions must not overlap.
#[inline(always)]
unsafe fn encode_avx512_inner(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize, upper: bool) {
    // SAFETY: all intrinsics below require AVX-512BW + VBMI,
    // guaranteed by #[target_feature].
    unsafe {
        let lut = _mm512_broadcast_i32x4(hex_lut(upper));
        let mask_lo = _mm512_set1_epi8(0x0F);
        // Byte-level interleave indices for vpermi2b.
        // For input byte k, output position 2k gets hex_hi[k] (index k, from first source)
        // and position 2k+1 gets hex_lo[k] (index 64+k, from second source).
        // idx0 covers input bytes 0..31 → output bytes 0..63.
        // idx1 covers input bytes 32..63 → output bytes 64..127.
        const INTERLEAVE_LO: [i8; 64] = {
            let mut a = [0i8; 64];
            let mut i = 0;
            while i < 32 {
                a[i * 2] = i as i8;
                a[i * 2 + 1] = (64 + i) as i8;
                i += 1;
            }
            a
        };
        const INTERLEAVE_HI: [i8; 64] = {
            let mut a = [0i8; 64];
            let mut i = 0;
            while i < 32 {
                a[i * 2] = (32 + i) as i8;
                a[i * 2 + 1] = (96 + i) as i8;
                i += 1;
            }
            a
        };
        let idx0 = _mm512_loadu_si512(INTERLEAVE_LO.as_ptr().cast());
        let idx1 = _mm512_loadu_si512(INTERLEAVE_HI.as_ptr().cast());

        while byte_len >= 64 {
            let chunk = _mm512_loadu_si512(src.cast());

            // Split nibbles.
            let lo = _mm512_and_si512(chunk, mask_lo);
            let hi = _mm512_and_si512(_mm512_srli_epi16(chunk, 4), mask_lo);

            // LUT lookup.
            let hex_lo = _mm512_shuffle_epi8(lut, lo);
            let hex_hi = _mm512_shuffle_epi8(lut, hi);

            // Byte-level interleave: one cross-lane permute per output register.
            let out0 = _mm512_permutex2var_epi8(hex_hi, idx0, hex_lo);
            let out1 = _mm512_permutex2var_epi8(hex_hi, idx1, hex_lo);

            _mm512_storeu_si512(dst.cast(), out0);
            _mm512_storeu_si512(dst.add(64).cast(), out1);

            src = src.add(64);
            dst = dst.add(128);
            byte_len -= 64;
        }

        // Tail: fall through to AVX2 for any remaining 32+ bytes, then SSSE3.
        if byte_len > 0 {
            encode_avx2_inner(src, dst, byte_len, upper);
        }
    }
}

/// Thin wrapper around [`encode_avx512_inner`]; see that function for details.
///
/// # Safety
///
/// Same as [`encode_avx512_inner`].
#[target_feature(enable = "avx512bw,avx512vbmi")]
pub unsafe fn encode_avx512(src: *const u8, dst: *mut u8, byte_len: usize, upper: bool) {
    unsafe { encode_avx512_inner(src, dst, byte_len, upper) }
}

/// Decode a single 512-bit register (64 hex chars → 32 output bytes) using
/// the Lemire algorithm, AVX-512BW variant.
///
/// Returns 32 decoded bytes and the check vector. Each check byte has its
/// sign bit set iff the corresponding input was invalid. The caller ORs
/// these vectors before extracting their sign bits.
///
/// # Safety
///
/// - The CPU must support AVX-512BW (caller must have `#[target_feature(enable = "avx512bw")]`).
#[inline(always)]
unsafe fn decode_chunk_512(chunk: __m512i) -> (__m256i, __m512i) {
    // SAFETY: caller guarantees AVX-512BW.
    unsafe {
        let delta_check = _mm512_broadcast_i32x4(decode_delta_check_128());
        let delta_rebase = _mm512_broadcast_i32x4(decode_delta_rebase_128());
        let one = _mm512_set1_epi8(1);
        let mask_hi = _mm512_set1_epi8(0x0F);
        let weights = _mm512_set1_epi16(0x0110);

        let vm1 = _mm512_sub_epi8(chunk, one);
        let hash_key = _mm512_and_si512(_mm512_srli_epi16(vm1, 4), mask_hi);

        let check = _mm512_add_epi8(vm1, _mm512_shuffle_epi8(delta_check, hash_key));
        let nibbles = _mm512_add_epi8(vm1, _mm512_shuffle_epi8(delta_rebase, hash_key));

        // Pack nibble pairs: hi*16 + lo via pmaddubsw, then truncate to u8.
        let packed16 = _mm512_maddubs_epi16(nibbles, weights);
        // vpmovwb: truncate 32×i16 → 32×u8 directly into a __m256i.
        // No cross-lane permute needed (replaces packuswb + vpermq fixup).
        let result = _mm512_cvtepi16_epi8(packed16);

        (result, check)
    }
}

/// Decode two possibly overlapping vectors and combine their validation flags.
///
/// # Safety
///
/// The CPU must support AVX-512BW.
#[inline(always)]
unsafe fn decode_pair_512(first: __m512i, last: __m512i) -> (__m256i, __m256i, __m512i) {
    // SAFETY: caller guarantees AVX-512BW.
    unsafe {
        let (decoded0, check0) = decode_chunk_512(first);
        let (decoded1, check1) = decode_chunk_512(last);
        (decoded0, decoded1, _mm512_or_si512(check0, check1))
    }
}

/// Hex-decode `input` into `output` using AVX-512BW.
///
/// Processes 128 hex chars (two `__m512i` loads → 64 output bytes) per
/// iteration. For 64–126 remaining characters, use one vector or two
/// overlapping vectors. Shorter tails use the AVX2 and SSSE3 paths.
/// Accumulates error bits across all chunks without branching on validity
/// (constant-time).
///
/// # Safety
///
/// - The CPU must support AVX-512BW (caller must have `#[target_feature(enable = "avx512bw")]`).
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[inline(always)]
unsafe fn decode_avx512_impl(mut src: *const u8, mut dst: *mut u8, mut byte_len: usize) -> u64 {
    // SAFETY: all intrinsics below require AVX-512BW (implies AVX-512F),
    // guaranteed by #[target_feature].
    unsafe {
        let mut flags = _mm512_setzero_si512();

        // AVX-512: 64 output bytes per iteration (128 hex chars).
        while byte_len >= 64 {
            let chunk0 = _mm512_loadu_si512(src.cast());
            let chunk1 = _mm512_loadu_si512(src.add(64).cast());

            let (decoded0, decoded1, check) = decode_pair_512(chunk0, chunk1);
            flags = _mm512_or_si512(flags, check);

            _mm256_storeu_si256(dst.cast(), decoded0);
            _mm256_storeu_si256(dst.add(32).cast(), decoded1);

            src = src.add(128);
            dst = dst.add(64);
            byte_len -= 64;
        }

        if byte_len == 0 {
            return _mm512_movepi8_mask(flags);
        }
        if byte_len < 32 {
            return _mm512_movepi8_mask(flags) | u64::from(decode_avx2_impl(src, dst, byte_len));
        }

        if byte_len > 32 {
            // The first and last vectors cover all 33–63 output bytes.
            // Both loads start on hex pairs, so stores agree on the overlap.
            let last = byte_len - 32;
            let chunk0 = _mm512_loadu_si512(src.cast());
            let chunk1 = _mm512_loadu_si512(src.add(2 * last).cast());

            let (decoded0, decoded1, check) = decode_pair_512(chunk0, chunk1);
            flags = _mm512_or_si512(flags, check);

            _mm256_storeu_si256(dst.cast(), decoded0);
            _mm256_storeu_si256(dst.add(last).cast(), decoded1);
        } else {
            // Exactly one unpaired vector (64 hex characters).
            let chunk = _mm512_loadu_si512(src.cast());
            let (decoded, check) = decode_chunk_512(chunk);
            _mm256_storeu_si256(dst.cast(), decoded);
            flags = _mm512_or_si512(flags, check);
        }
        _mm512_movepi8_mask(flags)
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// - The CPU must support AVX-512BW.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "avx512bw")]
#[doc(hidden)]
pub unsafe fn decode_avx512_inner(src: *const u8, dst: *mut u8, byte_len: usize) -> u64 {
    // SAFETY: caller guarantees AVX-512BW and pointer validity.
    unsafe { decode_avx512_impl(src, dst, byte_len) }
}

/// Hex-decode `input` into `output` using AVX-512BW.
///
/// Processes all chunks without short-circuiting on invalid input.
/// Falls through to [`decode_avx2`] for the tail.
/// Returns `Err(InvalidEncoding)` if any byte was invalid.
///
/// # Safety
///
/// - The CPU must support AVX-512BW.
/// - `src` must be [valid](core::ptr#safety) for reads of `byte_len * 2` bytes.
/// - `dst` must be [valid](core::ptr#safety) for writes of `byte_len` bytes.
/// - The `src[..byte_len * 2]` and `dst[..byte_len]` regions must not overlap.
#[target_feature(enable = "avx512bw")]
pub unsafe fn decode_avx512(src: *const u8, dst: *mut u8, byte_len: usize) -> Result<(), InvalidEncoding> {
    // SAFETY: caller guarantees AVX-512BW and pointer validity.
    if unsafe { decode_avx512_impl(src, dst, byte_len) } != 0 {
        Err(InvalidEncoding)
    } else {
        Ok(())
    }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using AVX-512BW SIMD.
///
/// Accumulate sign bits in a vector over pairs of 64-byte chunks, including
/// any final single chunk before mask extraction. AVX2 and SSSE3 handle
/// the remaining bytes.
///
/// Accumulates validity across all chunks without early exit (constant-time).
///
/// # Safety
///
/// - The CPU must support AVX-512BW (caller must have `#[target_feature(enable = "avx512bw")]`).
#[inline(always)]
unsafe fn check_avx512_impl(mut input: &[u8]) -> u64 {
    // SAFETY: all intrinsics below require AVX-512BW, guaranteed by #[target_feature].
    unsafe {
        let mut err_accum = 0u64;
        if input.len() >= 64 {
            let delta_check = _mm512_broadcast_i32x4(decode_delta_check_128());
            let one = _mm512_set1_epi8(1);
            let mask_hi = _mm512_set1_epi8(0x0F);
            let check_chunk = |chunk| {
                let vm1 = _mm512_sub_epi8(chunk, one);
                let hash_key = _mm512_and_si512(_mm512_srli_epi16(vm1, 4), mask_hi);
                _mm512_add_epi8(vm1, _mm512_shuffle_epi8(delta_check, hash_key))
            };

            let mut flags = _mm512_setzero_si512();
            while input.len() >= 128 {
                let a = check_chunk(_mm512_loadu_si512(input.as_ptr().cast()));
                let b = check_chunk(_mm512_loadu_si512(input.as_ptr().add(64).cast()));
                flags = _mm512_or_si512(flags, _mm512_or_si512(a, b));
                input = &input[128..];
            }
            if input.len() >= 64 {
                let check = check_chunk(_mm512_loadu_si512(input.as_ptr().cast()));
                flags = _mm512_or_si512(flags, check);
                input = &input[64..];
            }
            err_accum = _mm512_movepi8_mask(flags);
        }

        err_accum | u64::from(check_avx2_impl(input))
    }
}

/// Raw error-accumulator entry point for CT verification (`ct_valgrind`).
///
/// # Safety
///
/// Caller must ensure the CPU supports AVX-512BW.
#[cfg(feature = "_bench_internals")]
#[target_feature(enable = "avx512bw")]
#[doc(hidden)]
pub unsafe fn check_avx512_inner(input: &[u8]) -> u64 {
    // SAFETY: caller guarantees AVX-512BW.
    unsafe { check_avx512_impl(input) }
}

/// Check whether every byte in `input` is a valid hex ASCII character,
/// using AVX-512BW SIMD.
///
/// Processes all chunks without short-circuiting on invalid input.
///
/// # Safety
///
/// Caller must ensure the CPU supports AVX-512BW.
#[target_feature(enable = "avx512bw")]
pub unsafe fn check_avx512(input: &[u8]) -> bool {
    // SAFETY: caller guarantees AVX-512BW.
    unsafe { check_avx512_impl(input) == 0 }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::backend::test_support::exercise_backend;

    cpufeatures::new!(has_ssse3, "ssse3");
    cpufeatures::new!(has_avx2, "avx2");
    cpufeatures::new!(has_avx512bw, "avx512bw");
    cpufeatures::new!(has_avx512vbmi, "avx512bw", "avx512vbmi");

    #[test]
    fn ssse3_matches_scalar_oracle() {
        let available = cfg!(target_feature = "ssse3") || has_ssse3::init().get();
        if !available {
            return;
        }
        assert!(cfg!(miri) || has_ssse3::init().get());

        exercise_backend(
            |input, output| unsafe { encode_ssse3(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), false) },
            |input, output| unsafe { encode_ssse3(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), true) },
            |input, output| unsafe {
                decode_ssse3(input.as_ptr(), output.as_mut_ptr().cast(), output.len())
                    .map_err(|_| crate::error::Error::InvalidEncoding)
            },
            |input| unsafe { check_ssse3(input) },
        );
    }

    #[test]
    fn avx2_matches_scalar_oracle() {
        let available = cfg!(target_feature = "avx2") || has_avx2::init().get();
        if !available {
            return;
        }
        assert!(cfg!(miri) || has_avx2::init().get());

        exercise_backend(
            |input, output| unsafe { encode_avx2(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), false) },
            |input, output| unsafe { encode_avx2(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), true) },
            |input, output| unsafe {
                decode_avx2(input.as_ptr(), output.as_mut_ptr().cast(), output.len())
                    .map_err(|_| crate::error::Error::InvalidEncoding)
            },
            |input| unsafe { check_avx2(input) },
        );
    }

    /// Tests decode and check at the AVX-512BW tier (no VBMI required).
    /// Encode is tested separately in [`avx512vbmi_matches_scalar_oracle`]
    /// since it requires VBMI; here we fall through to AVX2 encode.
    #[test]
    fn avx512bw_matches_scalar_oracle() {
        let available = cfg!(target_feature = "avx512bw") || has_avx512bw::init().get();
        if !available {
            return;
        }
        assert!(cfg!(miri) || has_avx512bw::init().get());

        exercise_backend(
            |input, output| unsafe { encode_avx2(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), false) },
            |input, output| unsafe { encode_avx2(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), true) },
            |input, output| unsafe {
                decode_avx512(input.as_ptr(), output.as_mut_ptr().cast(), output.len())
                    .map_err(|_| crate::error::Error::InvalidEncoding)
            },
            |input| unsafe { check_avx512(input) },
        );
    }

    /// Tests encode at the AVX-512 VBMI tier (requires VBMI for `vpermi2b`).
    /// Decode and check are already covered by [`avx512bw_matches_scalar_oracle`].
    #[test]
    fn avx512vbmi_matches_scalar_oracle() {
        let available = cfg!(target_feature = "avx512vbmi") || has_avx512vbmi::init().get();
        if !available {
            return;
        }
        assert!(cfg!(miri) || has_avx512vbmi::init().get());

        exercise_backend(
            |input, output| unsafe { encode_avx512(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), false) },
            |input, output| unsafe { encode_avx512(input.as_ptr(), output.as_mut_ptr().cast(), input.len(), true) },
            |input, output| unsafe {
                decode_avx512(input.as_ptr(), output.as_mut_ptr().cast(), output.len())
                    .map_err(|_| crate::error::Error::InvalidEncoding)
            },
            |input| unsafe { check_avx512(input) },
        );
    }
}
