//! Backend dispatch layer.
//!
//! Selects the best available backend at compile time (and, for x86, at
//! runtime via [`platform::detect()`]) and exposes a uniform internal API.
//!
//! ## Feature flag
//!
//! `disable-simd` disables all SIMD and always uses the scalar backend.
//!
//! ## Dispatch order
//!
//! | Target          | Detection        | Priority                        |
//! |-----------------|------------------|---------------------------------|
//! | aarch64 (NEON)  | compile-time     | baseline on aarch64             |
//! | x86/x86_64      | runtime, cached in `AtomicU8` | AVX-512 VBMI > AVX-512BW > AVX2 > SSSE3 > scalar |
//! | wasm32 (SIMD128)| compile-time     | when `target_feature="simd128"` |
//! | everything else | —                | scalar fallback                 |
//!
//! The inner backend functions work with `MaybeUninit<u8>` output buffers
//! to avoid unnecessary zeroing.

pub mod scalar;

// Conditionally compile SIMD submodules.
#[cfg(all(not(feature = "disable-simd"), target_arch = "aarch64", target_feature = "neon"))]
pub mod neon;

#[cfg(all(not(feature = "disable-simd"), any(target_arch = "x86", target_arch = "x86_64")))]
pub mod x86;

#[cfg(all(not(feature = "disable-simd"), target_arch = "wasm32", target_feature = "simd128"))]
pub mod wasm;

use crate::error::Error;
use crate::platform::{self, Platform};
use core::mem::MaybeUninit;

/// Backend-level decode error (zero-size, no position info).
#[doc(hidden)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct InvalidEncoding;

/// Dispatch to the detected platform.
///
/// x86 SIMD arms are `unsafe` because the backend functions carry
/// `#[target_feature]`. Safety: [`platform::detect()`] only returns an x86
/// variant after confirming the CPU supports the required feature set.
///
/// List the x86 variants last, grouping those that share a kernel with `|`.
macro_rules! dispatch {
    (
        Scalar => $scalar:expr,
        Neon => $neon:expr,
        Wasm => $wasm:expr,
        $( $($tier:ident)|+ => $kernel:expr, )+
    ) => {
        match platform::detect() {
            Platform::Scalar => $scalar,
            #[cfg(all(not(feature = "disable-simd"), target_arch = "aarch64", target_feature = "neon"))]
            Platform::Neon => $neon,
            #[cfg(all(not(feature = "disable-simd"), target_arch = "wasm32", target_feature = "simd128"))]
            Platform::Wasm => $wasm,
            $(
                #[cfg(all(not(feature = "disable-simd"), any(target_arch = "x86", target_arch = "x86_64")))]
                $(Platform::$tier)|+ => $kernel,
            )+
        }
    };
}

/// Encode `input` bytes as hex into an uninitialized `output` buffer.
///
/// After a successful return, all `output[..input.len() * 2]` elements are
/// initialized with valid hex ASCII bytes.
///
/// Returns `Err(InvalidLength)` if `output.len() != input.len() * 2`.
#[inline]
pub fn encode(input: &[u8], output: &mut [MaybeUninit<u8>], upper: bool) -> Result<(), Error> {
    if output.len() != input.len() * 2 {
        return Err(Error::InvalidLength {
            expected: input.len() * 2,
            got: output.len(),
        });
    }
    let src = input.as_ptr();
    let dst = output.as_mut_ptr().cast::<u8>();
    let byte_len = input.len();
    // SAFETY: `src` and `dst` derived from valid, non-overlapping slice borrows.
    // The length check above guarantees `dst` is writable for `byte_len * 2`
    // bytes. CPU feature requirements are satisfied by `platform::detect()`
    // only returning a variant after confirming support.
    dispatch! {
        Scalar => unsafe { scalar::encode(src, dst, byte_len, upper) },
        Neon => unsafe { neon::encode(src, dst, byte_len, upper) },
        Wasm => unsafe { wasm::encode(src, dst, byte_len, upper) },
        Ssse3 => unsafe { x86::encode_ssse3(src, dst, byte_len, upper) },
        Avx2 | Avx512bw => unsafe { x86::encode_avx2(src, dst, byte_len, upper) },
        Avx512vbmi => unsafe { x86::encode_avx512(src, dst, byte_len, upper) },
    }
    Ok(())
}

/// Decode hex `input` into `output` without checking lengths.
///
/// `pub(crate)` so internal callers (e.g. [`HexStr::decode`]) can reach the
/// raw inner [`Result`] without the [`Error`]-mapping `match` that
/// [`decode`] adds. That match would otherwise be a data-dependent branch
/// (the validity bit lives in the discriminant), and bypassing it lets
/// callers like `HexStr::decode` use `unwrap_unchecked` to give the
/// optimizer enough information to remove the discriminant load entirely.
///
/// # Safety
///
/// Callers must guarantee `input.len() == output.len() * 2` (only checked via
/// `debug_assert_eq!`; violating this in release builds causes out-of-bounds
/// reads or writes).
///
/// [`HexStr::decode`]: crate::HexStr::decode
#[inline]
pub(crate) unsafe fn decode_no_length_check(
    input: &[u8],
    output: &mut [MaybeUninit<u8>],
) -> Result<(), InvalidEncoding> {
    debug_assert_eq!(input.len(), output.len() * 2);
    let src = input.as_ptr();
    let byte_len = output.len();
    let dst = output.as_mut_ptr().cast::<u8>();
    // SAFETY: `src` and `dst` derived from valid, non-overlapping slice borrows.
    // The caller-guaranteed length relationship makes src readable for
    // `byte_len * 2` bytes and dst writable for `byte_len`. CPU feature
    // requirements are satisfied by `platform::detect()` only returning a
    // variant after confirming support.
    dispatch! {
        Scalar => unsafe { scalar::decode(src, dst, byte_len) },
        Neon => unsafe { neon::decode(src, dst, byte_len) },
        Wasm => unsafe { wasm::decode(src, dst, byte_len) },
        Ssse3 => unsafe { x86::decode_ssse3(src, dst, byte_len) },
        Avx2 => unsafe { x86::decode_avx2(src, dst, byte_len) },
        Avx512bw | Avx512vbmi => unsafe { x86::decode_avx512(src, dst, byte_len) },
    }
}

/// Decode hex `input` into `output`.
///
/// Returns `Ok(())` on success, `Err(InvalidEncoding)` on invalid hex,
/// or `Err(InvalidLength)` if the buffer sizes are wrong.
pub fn decode(input: &[u8], output: &mut [MaybeUninit<u8>]) -> Result<(), Error> {
    if input.len() != output.len() * 2 {
        return Err(Error::InvalidLength {
            expected: output.len() * 2,
            got: input.len(),
        });
    }
    // SAFETY: `input.len() == output.len() * 2` was checked above.
    unsafe { decode_no_length_check(input, output) }.map_err(|InvalidEncoding| Error::InvalidEncoding)
}

/// Check if every byte in `input` is a valid hex ASCII character.
#[inline]
pub fn check(input: &[u8]) -> bool {
    dispatch! {
        Scalar => scalar::check(input),
        Neon => neon::check(input),
        Wasm => wasm::check(input),
        Ssse3 => unsafe { x86::check_ssse3(input) },
        Avx2 => unsafe { x86::check_avx2(input) },
        Avx512bw | Avx512vbmi => unsafe { x86::check_avx512(input) },
    }
}

#[cfg(test)]
#[allow(dead_code)]
pub(crate) mod test_support {
    use super::scalar;
    use crate::error::Error;
    use core::mem::MaybeUninit;

    // Cap to a SIMD-boundary-covering size under Miri so the cross-backend
    // oracle tests don't dominate the Miri wall clock.
    const MAX_SIZE: usize = if cfg!(miri) { 64 } else { 512 };

    /// Fill `size` fresh bytes from `rng`. Per-size loops thread one rng
    /// through their iterations so each gets a different byte stream
    /// rather than a re-seeded prefix.
    pub(crate) fn fill_input(rng: &mut rand_xoshiro::Xoshiro256PlusPlus, size: usize) -> alloc::vec::Vec<u8> {
        use rand_core::Rng;
        let mut buf = alloc::vec![0u8; size];
        rng.fill_bytes(&mut buf);
        buf
    }

    /// SAFETY: all elements of `buf` must have been initialized.
    pub(crate) unsafe fn assume_init_vec(buf: &[MaybeUninit<u8>]) -> alloc::vec::Vec<u8> {
        // SAFETY: caller guarantees all elements are initialized.
        buf.iter().map(|m| unsafe { m.assume_init() }).collect()
    }

    fn scalar_encode(input: &[u8], upper: bool) -> alloc::vec::Vec<u8> {
        let mut out = alloc::vec![0u8; input.len() * 2];
        // SAFETY: pointers derived from valid slices with correct lengths.
        unsafe { scalar::encode(input.as_ptr(), out.as_mut_ptr(), input.len(), upper) };
        out
    }

    /// Exercise a SIMD backend's encode/decode/check against the scalar oracle
    /// for every size in 0..=MAX_SIZE.
    pub(crate) fn exercise_backend<EL, EU, D, C>(encode_lower: EL, encode_upper: EU, decode: D, check: C)
    where
        EL: Fn(&[u8], &mut [MaybeUninit<u8>]),
        EU: Fn(&[u8], &mut [MaybeUninit<u8>]),
        D: Fn(&[u8], &mut [MaybeUninit<u8>]) -> Result<(), Error>,
        C: Fn(&[u8]) -> bool,
    {
        use rand_core::SeedableRng;
        let mut rng = rand_xoshiro::Xoshiro256PlusPlus::seed_from_u64(0xdeadbeaf);
        for size in 0..=MAX_SIZE {
            let input = fill_input(&mut rng, size);
            let hex_len = size * 2;
            let expected_lower = scalar_encode(&input, false);
            let expected_upper = scalar_encode(&input, true);

            // Encode lower
            let mut lower_out = alloc::vec![MaybeUninit::uninit(); hex_len];
            encode_lower(&input, &mut lower_out);
            // SAFETY: `encode_lower` initialized all `hex_len` bytes.
            let lower = unsafe { assume_init_vec(&lower_out) };
            assert_eq!(lower, expected_lower, "lower encode mismatch at size {size}");

            // Encode upper
            let mut upper_out = alloc::vec![MaybeUninit::uninit(); hex_len];
            encode_upper(&input, &mut upper_out);
            // SAFETY: `encode_upper` initialized all `hex_len` bytes.
            let upper = unsafe { assume_init_vec(&upper_out) };
            assert_eq!(upper, expected_upper, "upper encode mismatch at size {size}");

            // Decode
            let mut decoded = alloc::vec![MaybeUninit::uninit(); size];
            decode(&expected_lower, &mut decoded).unwrap_or_else(|e| panic!("decode failed at size {size}: {e}"));
            // SAFETY: `decode` initialized all `size` bytes on Ok.
            let dec = unsafe { assume_init_vec(&decoded) };
            assert_eq!(dec, input, "decode mismatch at size {size}");

            // Check
            assert!(check(&expected_lower), "check rejected valid hex at size {size}");

            // Exercise each position in the overlapping prefix and suffix,
            // both on its own and after a full AVX-512 decode block.
            if (1..16).contains(&size) || (65..80).contains(&size) {
                let mut hex = expected_upper;
                let tail_start = if size < 16 { 0 } else { 128 };
                // Backend validators also accept odd character counts.
                assert!(check(&hex[..hex_len - 1]));
                for pos in tail_start..hex_len {
                    let saved = hex[pos];
                    hex[pos] = 0xff;
                    assert!(!check(&hex), "check missed position {pos} at size {size}");
                    if pos < hex_len - 1 {
                        assert!(
                            !check(&hex[..hex_len - 1]),
                            "odd check missed position {pos} at size {size}"
                        );
                    }
                    assert_eq!(
                        decode(&hex, &mut decoded),
                        Err(Error::InvalidEncoding),
                        "decode missed position {pos} at size {size}"
                    );
                    hex[pos] = saved;
                }
            }

            // Invalid input: inject bad byte and verify error
            if hex_len >= 4 {
                let bad_index = hex_len / 2 + 1; // somewhere in the middle
                let mut invalid = expected_lower.clone();
                invalid[bad_index] = b'G';

                let mut inv_out = alloc::vec![MaybeUninit::uninit(); size];
                assert_eq!(
                    decode(&invalid, &mut inv_out),
                    Err(Error::InvalidEncoding),
                    "decode wrong error at size {size}"
                );

                assert!(!check(&invalid), "check accepted invalid hex at size {size}");
            }
        }

        // A single bad lane must survive later valid vectors, the unpaired
        // vector and the short tail. 'G' maps to 16 in the Wasm decoder,
        // so checking only the sign bit before packing would miss it.
        const HEX_LEN: usize = 2 * 128 + 64 + 32 + 14;
        let mut hex = [b'0'; HEX_LEN];
        let mut decoded = [MaybeUninit::uninit(); HEX_LEN / 2];
        for pos in (0..HEX_LEN).step_by(16).chain([HEX_LEN - 1]) {
            hex[pos] = b'G';
            assert!(!check(&hex), "check lost error at {pos}");
            assert_eq!(
                decode(&hex, &mut decoded),
                Err(Error::InvalidEncoding),
                "decode lost error at {pos}"
            );
            hex[pos] = b'0';
        }
    }
}

/// SIMD chunk boundary tests — ensures no invalid byte is missed at
/// the transitions between SIMD chunks and tail processing.
#[cfg(test)]
mod boundary_tests {
    extern crate alloc;
    use alloc::vec;
    use alloc::vec::Vec;
    use core::mem::MaybeUninit;

    use super::test_support::{assume_init_vec, fill_input};
    use super::{check, decode, encode};
    use crate::error::Error;

    /// Decoded sizes around single and paired vectors. The 24, 48 and 96
    /// byte cases exercise a pair followed by one vector at each width.
    const BOUNDARY_SIZES: &[usize] = &[
        7, 8, 9, 15, 16, 17, 23, 24, 25, 31, 32, 33, 47, 48, 49, 63, 64, 65, 95, 96, 97, 127, 128, 129,
    ];

    fn encode_hex(input: &[u8]) -> Vec<u8> {
        let mut out = vec![MaybeUninit::uninit(); input.len() * 2];
        encode(input, &mut out, false).expect("encode failed");
        // SAFETY: `encode` initialized all `input.len() * 2` bytes.
        unsafe { assume_init_vec(&out) }
    }

    #[test]
    fn decode_invalid_byte_at_every_position_boundary_sizes() {
        use rand_core::SeedableRng;
        let mut rng = rand_xoshiro::Xoshiro256PlusPlus::seed_from_u64(0xb0_ba_b0_b0);
        for &size in BOUNDARY_SIZES {
            let input = fill_input(&mut rng, size);
            let hex = encode_hex(&input);
            let hex_len = hex.len();

            // Baseline: valid hex decodes correctly.
            let mut out = vec![MaybeUninit::uninit(); size];
            decode(&hex, &mut out).unwrap_or_else(|e| panic!("decode failed at size {size}: {e}"));
            // SAFETY: `decode` initialized all `size` bytes.
            let decoded = unsafe { assume_init_vec(&out) };
            assert_eq!(decoded, input, "decode mismatch at size {size}");

            assert!(check(&hex), "check rejected valid hex at size {size}");

            // Inject invalid byte at every position.
            for pos in 0..hex_len {
                let mut bad = hex.clone();
                bad[pos] = b'Z';

                let mut d_out = vec![MaybeUninit::uninit(); size];
                let res = decode(&bad, &mut d_out);
                assert!(res.is_err(), "decode accepted invalid byte at pos {pos} (size {size})");
                assert_eq!(
                    res,
                    Err(Error::InvalidEncoding),
                    "decode wrong error at pos {pos} (size {size})"
                );

                assert!(!check(&bad), "check accepted invalid byte at pos {pos} (size {size})");
            }
        }
    }

    #[test]
    fn encode_decode_roundtrip_boundary_sizes() {
        use rand_core::SeedableRng;
        let mut rng = rand_xoshiro::Xoshiro256PlusPlus::seed_from_u64(0xb0_ba_b0_b0);
        for &size in BOUNDARY_SIZES {
            let input = fill_input(&mut rng, size);
            let hex_len = size * 2;

            // Lower-case roundtrip
            let mut lower = vec![MaybeUninit::uninit(); hex_len];
            encode(&input, &mut lower, false).expect("encode lower failed");
            // SAFETY: `encode` initialized all `hex_len` bytes.
            let lower_hex = unsafe { assume_init_vec(&lower) };
            let mut dec = vec![MaybeUninit::uninit(); size];
            decode(&lower_hex, &mut dec).unwrap_or_else(|e| panic!("roundtrip(lower) failed at {size}: {e}"));
            // SAFETY: `decode` initialized all `size` bytes.
            let result = unsafe { assume_init_vec(&dec) };
            assert_eq!(result, input, "lower roundtrip mismatch at size {size}");

            // Upper-case roundtrip
            let mut upper = vec![MaybeUninit::uninit(); hex_len];
            encode(&input, &mut upper, true).expect("encode upper failed");
            // SAFETY: `encode` initialized all `hex_len` bytes.
            let upper_hex = unsafe { assume_init_vec(&upper) };
            let mut dec2 = vec![MaybeUninit::uninit(); size];
            decode(&upper_hex, &mut dec2).unwrap_or_else(|e| panic!("roundtrip(upper) failed at {size}: {e}"));
            // SAFETY: `decode` initialized all `size` bytes.
            let result2 = unsafe { assume_init_vec(&dec2) };
            assert_eq!(result2, input, "upper roundtrip mismatch at size {size}");
        }
    }

    /// Test every position in a large input — no assumptions about SIMD
    /// chunk sizes. If the implementation changes its chunk widths, this
    /// test still covers every boundary.
    #[test]
    fn decode_invalid_at_every_position_large() {
        use rand_core::SeedableRng;
        const DECODED_LEN: usize = 256;
        const HEX_LEN: usize = DECODED_LEN * 2;

        let mut rng = rand_xoshiro::Xoshiro256PlusPlus::seed_from_u64(0xb0_ba_b0_b0);
        let input = fill_input(&mut rng, DECODED_LEN);
        let hex = encode_hex(&input);
        assert_eq!(hex.len(), HEX_LEN);

        for pos in 0..HEX_LEN {
            let mut bad = hex.clone();
            bad[pos] = b'Z';

            let mut d_out = vec![MaybeUninit::uninit(); DECODED_LEN];
            let res = decode(&bad, &mut d_out);
            assert!(res.is_err(), "decode missed invalid byte at pos {pos}");
            assert_eq!(res, Err(Error::InvalidEncoding), "decode wrong error at pos {pos}");

            assert!(!check(&bad), "check missed invalid byte at pos {pos}");
        }
    }
}
