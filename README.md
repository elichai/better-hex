# better-hex

Fast, constant-time hex encoding and decoding with SIMD and `const fn`.

`no_std` compatible. MIT OR Apache-2.0.

## Features

- **Constant-time codec APIs** — the encoding, decoding, and checking functions are
  constant-time w.r.t. the *content* of valid hex input:
  - No memory-resident lookup tables — branchless arithmetic on the scalar
    path, register-only SIMD LUTs on the SIMD paths.
  - No data-dependent branches; errors accumulate without short-circuit.
  - Scope: the input *length* is not secret (loop bounds depend on it).
    For `decode` / `check`, *whether* the input was valid hex is observable
    via the `Result` / `bool` return — the *content* of an invalid byte is
    not leaked through timing.
  - **Exception: the `hex!` parser is not constant-time.** Its data-dependent
    prefix and separator handling runs only during compile-time evaluation.
- **SIMD** — x86 (SSSE3 / AVX2 / AVX-512 BW + VBMI), AArch64 (NEON),
  WebAssembly (SIMD128). Runtime CPU feature detection on x86; compile-time
  selection on AArch64 and WASM.
- **`const fn`** — compile-time `encode`, `decode`, and `check` via the
  branchless scalar backend.
- **`hex!`** — compile-time byte arrays from hex string literals,
  const string expressions, or multiline input, with optional `0x` prefixes.
  Always available, including without `std` or `alloc`. **Its compile-time
  parser is not constant-time.**
- **Stack hex strings** — [`HexStr<N>`] and [`PrefixedHexStr<N>`] hold the
  hex encoding of `N` input bytes with zero heap allocation and zero
  per-instance overhead (the `"0x"` marker lives in a ZST field when
  absent).
- **Extensible output** — the [`HexTarget`] trait covers `String`,
  `heapless::String<CAP>`, `arrayvec::ArrayString<CAP>`, and any downstream
  type, letting SIMD encoders write straight into the target's buffer with
  no intermediate copy.
- **Serde** — constant-time hex helpers for `[u8; N]`, `Vec<u8>`, `Box<[u8]>`,
  `Cow<'_, [u8]>`, `heapless::Vec`, and `arrayvec::ArrayVec` fields,
  in `lower` / `upper` / `prefixed` / `upper_prefixed` variants.
  Deserialization into a fixed-size array is alloc-free; serialization is
  always alloc-free for `[u8; N]` (`N <= 512`, stack-encoded via `HexStr<N>`),
  and alloc-free for dynamic slices/larger arrays with serializers that override
  `Serializer::collect_str` (e.g. `serde_json`, `serde_yaml`).

## Decoding case behavior

Encoding produces canonical case — `encode` / `encode_lower` always emit
`[0-9a-f]`, `encode_upper` always emits `[0-9A-F]`. Decoding is **case-
insensitive** — `decode`, `check`, `HexStr::from_str`, the `FromHex`
impls, and the serde `deserialize` paths accept upper, lower, and mixed
case hex characters in the same input. Each serde submodule's case
choice (`upper` / `lower` etc.) is the *output* format only; the input
side is uniform.

```rust
let bytes: [u8; 4] = better_hex::decode("DeAdBeEf")?;
assert_eq!(bytes, [0xde, 0xad, 0xbe, 0xef]);
```

[`HexStr<N>`]: https://docs.rs/better-hex/latest/better_hex/struct.HexStr.html
[`PrefixedHexStr<N>`]: https://docs.rs/better-hex/latest/better_hex/type.PrefixedHexStr.html
[`HexTarget`]: https://docs.rs/better-hex/latest/better_hex/trait.HexTarget.html

## Quick start

```rust
// Encode
let hex: String = better_hex::encode(b"hello")?;       // "68656c6c6f"
let hex: String = better_hex::encode_upper(b"hello")?;  // "68656C6C6F"

// Stack-allocated, zero-copy
use better_hex::HexStr;
let s: HexStr<5> = HexStr::encode_lower(b"hello");
println!("{s}");                                       // "68656c6c6f"

// Const (compile time)
const HEX: HexStr<5> = HexStr::const_encode_lower(b"hello");

// Decode
let bytes: Vec<u8> = better_hex::decode(b"68656c6c6f")?;
let arr: [u8; 5] = better_hex::decode(b"68656c6c6f")?;

// Hex literals: mixed case, optional prefixes, and const expressions
const INPUT: &str = "0xdead";
const BYTES: [u8; 4] = better_hex::hex!(INPUT, "BE_EF");
assert_eq!(BYTES, [0xde, 0xad, 0xbe, 0xef]);
```

**Timing exception:** `hex!` uses data-dependent branches and memory accesses
to handle prefixes and separators. **Its parser is not constant-time.**
The macro forces parsing and decoding to happen at compile time, including
when invoked inside an ordinary function; no input parsing runs at runtime.
Compilation time has no constant-time guarantee. Direct runtime calls to the
hidden normalization helpers also have no constant-time guarantee. Use the
codec APIs (`decode`, `decode_to_slice`, etc.) for runtime data under the
documented timing guarantees.

`hex!` accepts adjacent string literals (`hex!("de" "ad")`)
or comma-separated const `&str` expressions. Each input accepts mixed-case
hex digits and one optional leading `0x` or `0X` prefix. Spaces, tabs, CR/LF
line endings, and underscores are ignored, including before the prefix and
between a byte's digits. The prefix must be contiguous. Colons and all other
non-hex characters are rejected. Each input must contain an even number of
hex digits after removing its prefix and separators. The remaining digits
are paired from left to right: `hex!("0 201")` produces `[0x02, 0x01]`, while
`hex!("201")` is rejected at compile time. No zero padding or partial byte
is produced. Empty inputs, including a prefix alone, contribute no bytes;
`hex!()` produces `[u8; 0]`. Invalid input causes a compilation
error, including inside ordinary functions. Runtime variables are not
accepted.

Code using `hex_literal::hex!` can retain the `hex!` name with
`use better_hex::hex;`. The rules above apply: colons must be removed or
replaced with supported separators.

## Comparison with related crates

| | [hex] | [const-hex] | [faster-hex] | [base16ct] | **better-hex** |
|---|:---:|:---:|:---:|:---:|:---:|
| SIMD encode / decode / check | — | x86, NEON, WASM | x86 (partial NEON) | — | x86 (incl. AVX-512), NEON, WASM |
| Constant-time codec APIs | — | — | — | scalar only | scalar + SIMD (default) |
| `const fn` encode / decode / check | — | encode | — | — | all three |
| Stack hex string | — | `Buffer<N>` (2 B prefix overhead) | — | — | `HexStr<N>` (zero overhead) |
| Extensible output trait | — | — | — | — | `HexTarget` |
| Alloc-free serde for `[u8; N]` | deserialize only | full¹ | — | n/a | **full** |
| `no_std` | yes | yes | yes | yes | yes |

¹ const-hex serialize is alloc-free with serializers that override `Serializer::collect_str` (e.g. `serde_json`, `serde_yaml`); the default `collect_str` formats into a temporary `String`. better-hex's `[u8; N]` path (`N <= 512`) stack-encodes into a `HexStr<N>` and calls `serialize_str` directly, so it is alloc-free regardless of the serializer (larger arrays stream through `collect_str`).

[hex]: https://github.com/KokaKiwi/rust-hex
[const-hex]: https://github.com/danipopes/const-hex
[faster-hex]: https://github.com/nervosnetwork/faster-hex
[base16ct]: https://github.com/RustCrypto/formats/tree/master/base16ct

## Benchmarks

![Throughput comparison vs const-hex, faster-hex, base16ct, and hex on x86_64 AVX-512 and AArch64 NEON](docs/benchmarks.svg)

<details>
<summary>Full numbers (32 B and 16 KiB, zero-allocation slice APIs)</summary>

Encode throughput is measured in raw input bytes; decode and check throughput are measured in hex input bytes (2× decoded length). `hex` is measured via `hex::encode` / `hex::decode` (allocating, as in `benches/compare.rs`).

**AMD EPYC 9B45 (Zen 5, AVX-512BW + VBMI, `rustc 1.99.0`, 50 samples):**

| Operation (input) | **better-hex** (CT) | [const-hex] | [faster-hex] | [base16ct] (CT) | [hex] |
|---|---:|---:|---:|---:|---:|
| `encode_to_slice` (32 B) | 11.1 GiB/s | **12.2 GiB/s** | 5.8 GiB/s | 5.8 GiB/s | 0.24 GiB/s |
| `encode_to_slice` (16 KiB) | **61.2 GiB/s** | 37.9 GiB/s | 29.7 GiB/s | 5.8 GiB/s | 0.30 GiB/s |
| `decode_to_slice` (32 B) | **13.5 GiB/s** | 12.8 GiB/s | 7.1 GiB/s | 2.6 GiB/s | 0.18 GiB/s |
| `decode_to_slice` (16 KiB) | **77.0 GiB/s** | 40.7 GiB/s | 10.6 GiB/s | 2.7 GiB/s | 0.24 GiB/s |
| `check` (32 B) | **20.2 GiB/s** | 8.7 GiB/s | — | — | — |
| `check` (16 KiB) | **116.1 GiB/s** | 60.0 GiB/s | — | — | — |

**Apple M5 Pro (AArch64 NEON, `rustc 1.100.0`, 30 samples):**

| Operation (input) | **better-hex** (CT) | [const-hex] | [faster-hex] | [base16ct] (CT) | [hex] |
|---|---:|---:|---:|---:|---:|
| `encode_to_slice` (32 B) | 13.3 GiB/s | 13.0 GiB/s | 2.5 GiB/s | **14.0 GiB/s** | 0.70 GiB/s |
| `encode_to_slice` (16 KiB) | 38.8 GiB/s | **39.0 GiB/s** | 3.0 GiB/s | 14.0 GiB/s | 0.81 GiB/s |
| `decode_to_slice` (32 B) | **22.0 GiB/s** | 20.5 GiB/s | 2.4 GiB/s | 4.3 GiB/s | 0.30 GiB/s |
| `decode_to_slice` (16 KiB) | **23.1 GiB/s** | 22.1 GiB/s | 2.4 GiB/s | 4.5 GiB/s | 0.43 GiB/s |
| `check` (32 B) | **33.0 GiB/s** | 23.1 GiB/s | — | — | — |
| `check` (16 KiB) | **35.8 GiB/s** | 31.6 GiB/s | — | — | — |

Reproduce locally:

```sh
cargo bench --bench compare --features _bench_base16ct,_bench_const_hex,_bench_faster_hex,_bench_hex
```

</details>

### Benchmarking a pull request

By default, PRs run each benchmark case once as a smoke test. Add the
`benchmark` label to time all five CI suites on x86-64 and AArch64. Each job
measures the base commit and the PR merge commit on the same runner. The bot
posts a comparison and a link to the raw results when all suites pass.

This is a one-time request. Pushing a commit or removing the label before
the report is ready suppresses the comment. Remove and reapply the label
to measure a new revision. Only pushes to main update the benchmark dashboard.

## Testing

### SIMD code generation

Run `python3 scripts/check-codegen.py` from the repository root with the CI
Rust toolchain and the `x86_64-unknown-linux-gnu`, `aarch64-unknown-linux-gnu`
and `wasm32-unknown-unknown` targets installed. The script cross-compiles
release assembly and checks each kernel for a representative SIMD instruction
and residual bounds panic paths. It requires no target hardware or emulators.

Compiler updates can change instruction selection. Inspect any failing kernel
before updating its expected pattern. These checks complement the functional
tests and Valgrind timing checks.

### Fuzzing

Three [cargo-fuzz] targets in `fuzz/fuzz_targets/` cover the public API:

- **`oracle`** — cross-backend differential fuzzing. Every SIMD tier the host
  CPU exposes (SSSE3 / AVX2 / AVX-512BW / AVX-512 VBMI on x86, NEON on
  aarch64) plus the runtime-dispatched API are checked against an in-fuzz
  scalar naïve encoder / decoder for every input. Any disagreement on
  encode, decode, or check output (modulo documented case-folding behavior)
  is a bug.
- **`api`** — round-trip and length-error checks across `encode_to_slice`,
  `encode_to_slice_upper`, `decode_to_slice`, `const_check`,
  `const_decode_to_array`, and `decode::<[u8; 4]>`.
- **`hex_str`** — `HexStr<N>` and `PrefixedHexStr<N>` `FromStr` parsing,
  decoding, and lowercase re-encoding round-trips.

Run locally with `./fuzz/fuzz.sh` (defaults to 60 s per target; configurable
via `FUZZ_SECONDS`). The script runs `cargo fuzz` in `--release` with
`--debug-assertions`, `--careful` (extra std instrumentation), and
`--sanitizer address` so local and CI runs stay byte-identical.

CI fuzzes every PR and push to `main` for 60 s/target on both `x86_64` and
`aarch64` Linux. A scheduled run every three days does a 5-minute campaign
per target.

The fuzz crate has a separate `fuzz/Cargo.lock`. The release-PR workflow
automatically refreshes and verifies it after release-plz prepares a version
bump, then commits it to the same PR. For manual version or dependency changes,
refresh it from the repository root and commit the updated lockfile:

```bash
cargo update --manifest-path fuzz/Cargo.toml -p better-hex
```

The seed corpus lives on the orphan branch [`fuzz-corpus`][corpus-branch] —
no shared history with `main`, one directory per target, libFuzzer's
content-addressed (sha1) filenames so concurrent matrix jobs never collide.
Scheduled and post-merge runs push newly-discovered inputs back to that
branch; PR runs stay read-only. To work with the corpus locally:

```bash
git fetch origin fuzz-corpus
git worktree add ../better-hex-corpus fuzz-corpus
cp -n ../better-hex-corpus/oracle/* fuzz/corpus/oracle/
./fuzz/fuzz.sh oracle
```

[cargo-fuzz]: https://github.com/rust-fuzz/cargo-fuzz
[corpus-branch]: https://github.com/elichai/better-hex/tree/fuzz-corpus

### Miri

Every PR runs the test suite under [Miri] to catch UB, out-of-bounds reads
from SIMD loads/stores, provenance violations, and unsoundness in `unsafe`
blocks. The matrix exercises each backend directly by toggling
`-C target-feature` so Miri actually interprets the SSSE3 / AVX2 / AVX-512BW
/ AVX-512 VBMI / NEON code paths rather than the scalar fallback:

| Target                          | Features                          |
|---------------------------------|-----------------------------------|
| `x86_64-unknown-linux-gnu`      | scalar (via `disable-simd`)       |
| `x86_64-unknown-linux-gnu`      | `+ssse3`                          |
| `x86_64-unknown-linux-gnu`      | `+avx2`                           |
| `x86_64-unknown-linux-gnu`      | `+avx512bw`                       |
| `x86_64-unknown-linux-gnu`      | `+avx512vbmi`                     |
| `i686-unknown-linux-gnu`        | `+ssse3`                          |
| `aarch64-unknown-linux-gnu`     | `+neon` (cross-interpreted)       |

WASM is covered by the regular CI workflow instead; Miri only promises
Linux/macOS/Windows targets.

Both `cargo miri test` and `cargo miri test --doc` run with proptest tuned
for Miri's slow interpreter (`PROPTEST_CASES=8`).

[Miri]: https://github.com/rust-lang/miri

## Development

CI validation, Valgrind, and benchmarks use Rust **1.97.0**. Toolchain updates
are explicit so new compiler warnings do not break unrelated pull requests.
Use `cargo +1.97.0 test` and `cargo +1.97.0 clippy` to match these jobs locally.

A pre-commit hook in [`.githooks/`](.githooks/) runs `cargo fmt --check` and
`cargo clippy -D warnings` (mirroring the CI `Format` and `Clippy` jobs) before
each commit. Enable it once per clone:

```sh
git config core.hooksPath .githooks
```

It only runs when Rust files are staged; bypass a single commit with
`git commit --no-verify`.

## Acknowledgments

This crate builds on algorithms, ideas, and API design from the following
crates and research. Licenses are noted; all are permissive.

### Crates inspected

- **[const-hex](https://github.com/danipopes/const-hex)** by DaniPopes —
  SSSE3/AVX2 `pshufb`-based SIMD encode; `const fn` encode; `Buffer<N>`
  stack-hex type; Mula–Langdale decode (used in earlier iterations of this
  crate's design) —
  **MIT OR Apache-2.0**

- **[faster-hex](https://github.com/nervosnetwork/faster-hex)** by Nervos Foundation —
  x86 SIMD encode/decode techniques; `pshufb` nibble LUT approach —
  **MIT**
  (Copyright © 2018 Nervos Foundation)

- **[hex](https://github.com/KokaKiwi/rust-hex)** by KokaKiwi / The rust-hex Developers —
  `FromHex` / `ToHex` trait API design, serde helpers —
  **MIT OR Apache-2.0**
  (Copyright © 2013–2014 The Rust Project Developers; © 2015–2020 The rust-hex Developers)

- **[base16ct](https://github.com/RustCrypto/formats/tree/master/base16ct)** (RustCrypto) —
  constant-time scalar encode/decode arithmetic (the branchless nibble
  encoding and the three-range branchless decode used in `scalar.rs`);
  CT encode/decode API design —
  **MIT OR Apache-2.0**
  (Copyright © 2014 Steve "Sc00bz" Thomas; © 2022–2025 The RustCrypto Project Developers)

- **[hex-conservative](https://github.com/rust-bitcoin/hex-conservative)** (rust-bitcoin) —
  `HexStr`-style display formatting; `no_std` API design patterns —
  **CC0 1.0 Universal** (public domain dedication)

- **[data-encoding](https://github.com/ia0/data-encoding)** by Julien Cretin —
  general-purpose base-N encoding design; `no_std` / allocation-free
  patterns; validation-before-decode structure —
  **MIT**
  (Copyright © 2015–2020 Julien Cretin; © 2017–2020 Google Inc.)

### Algorithm references

- **Daniel Lemire** — "Fast hexadecimal decoding" (2023) —
  The subtract-1 + `pshufb` classification scheme used for x86 SIMD decode
  and validation (`delta_check` / `delta_rebase` tables in `x86.rs`).
  <https://lemire.me/blog/2023/12/22/fast-hexadecimal-decoding/>

- **Daniel Lemire** — "Decoding base16 sequences quickly" (2023) —
  Earlier analysis motivating the subtract-1 hashing trick.
  <https://lemire.me/blog/2023/07/27/decoding-base16-sequences-quickly/>

- **Daniel Lemire** — "Parsing short hexadecimal strings efficiently" (2019) —
  Branchless scalar nibble classification using signed-overflow range masks
  (influences the `ct_decode_nibble` function in `scalar.rs`).
  <https://lemire.me/blog/2019/04/17/parsing-short-hexadecimal-strings-efficiently/>

- **Wojciech Muła & Daniel Langdale** — SIMD nibble-decode algorithm —
  The min-of-two-paths approach (digit path + alpha path merged via
  `vminq_u8` / `u8x16_min`) used in the NEON and WASM decode backends.
  Referenced implementation: <https://github.com/WojciechMula/toys/tree/master/hex>

- **Steve "Sc00bz" Thomas** — ConstTimeEncoding —
  Original constant-time branchless hex arithmetic (encode: sign-bit mask
  for letter/digit selection; decode: three overlapping range-masked sums
  with error accumulation). Ported into Rust by the RustCrypto project in
  `base16ct` and adapted here in `src/backend/scalar.rs`.
  <https://tobtu.com/dectobase16ct.php>
