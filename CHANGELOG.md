# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.2.2](https://github.com/elichai/better-hex/compare/v1.2.1...v1.2.2) - 2026-12-23

### Other

- decode one remaining 32-character vector with AVX2 ([#58](https://github.com/elichai/better-hex/pull/58))

## [1.2.1](https://github.com/elichai/better-hex/compare/v1.2.0...v1.2.1) - 2026-12-21

### Fixed

- prevent hex! from shadowing caller constants ([#40](https://github.com/elichai/better-hex/pull/40))

### Other

- streamline x86 hex encoding and validation and bound Wasm and NEON tails ([#57](https://github.com/elichai/better-hex/pull/57))
- show and diff the full assembly of all 15 SIMD kernels ([#47](https://github.com/elichai/better-hex/pull/47))
- update checkout to v7 and pin Rust 1.100.1 ([#36](https://github.com/elichai/better-hex/pull/36))
- handle short x86 and NEON tails with bounded SIMD loads ([#54](https://github.com/elichai/better-hex/pull/54))
- smoke-test PRs by default and compare benchmarks on demand ([#53](https://github.com/elichai/better-hex/pull/53))
- *(serde)* share deserializers between case variants ([#45](https://github.com/elichai/better-hex/pull/45))
- explain how input size and CPU affect const fn performance at runtime ([#52](https://github.com/elichai/better-hex/pull/52))
- construct HexStr in its own module and remove Container::Handle ([#49](https://github.com/elichai/better-hex/pull/49))
- restrict raw decoding to byte containers in the type signature ([#48](https://github.com/elichai/better-hex/pull/48))
- use flat match arms for SIMD dispatch ([#42](https://github.com/elichai/better-hex/pull/42))
- *(deps)* bump the cargo-minor-patch group across 1 directory with 5 updates ([#39](https://github.com/elichai/better-hex/pull/39))
- *(deps)* bump faster-hex from 0.10.0 to 2.1.0 ([#38](https://github.com/elichai/better-hex/pull/38))
- use checked slice advances in SIMD validators ([#43](https://github.com/elichai/better-hex/pull/43))
- fail CT checks when Memcheck is inactive and report available tiers ([#46](https://github.com/elichai/better-hex/pull/46))
- share ToHex slice delegation across five container types ([#50](https://github.com/elichai/better-hex/pull/50))
- declare Rust 1.93 as the minimum library toolchain ([#51](https://github.com/elichai/better-hex/pull/51))
- use the spare capacity APIs in heapless and ArrayVec ([#44](https://github.com/elichai/better-hex/pull/44))
- make examples and links work without alloc or serde ([#41](https://github.com/elichai/better-hex/pull/41))
- *(deps)* bump crabgrind from 0.2.6 to 0.6.0 ([#22](https://github.com/elichai/better-hex/pull/22))

## [1.2.0](https://github.com/elichai/better-hex/compare/v1.1.1...v1.2.0) - 2026-11-29

### Added

- accept spaces and underscores in hex macro

### Fixed

- mark backend::decode_no_length_check as unsafe fn
- check even length before allocating and complete container trait impls
- drop unused serde derive/alloc features and docs.rs all-features
- make slice_as_uninit_mut unsafe and simplify MaybeUninit helpers
- enforce target_feature on x86 bench_internals and use unsigned accumulators

### Other

- *(deps)* bump the cargo-minor-patch group across 1 directory with 9 updates
- *(scalar)* accumulate check_inner in u16 to avoid x86 partial-register stall
- add throughput comparison chart against other hex crates
- *(neon)* restore encode control flow to avoid small-input regression
- *(bench)* avoid udiv in Buffers::next
- *(x86)* drop 32-byte AVX-512BW decode tail to avoid ZMM on short inputs
- strengthen CT/property/edge coverage and clean up benches and docs
- remove transmute in platform cache and improve HexStr/HexDisplay ergonomics
- optimize SIMD check/decode paths, inline backend::check, avoid zeroing in const decode
- refresh fuzz lockfile in release-plz PRs
- check both lockfiles and fix stale fuzz lockfile
- strengthen hex literal normalization coverage

### Added

- `hex!` accepts spaces, tabs, and underscores as formatting separators,
  alongside CR/LF. Separators do not define byte boundaries; an odd number
  of hex digits is still rejected at compile time without padding.

## [1.1.1](https://github.com/elichai/better-hex/compare/v1.1.0...v1.1.1) - 2026-11-24

### Other

- lead hex timing sections with compile-time-only use
- make hex parser timing exception explicit

## [1.1.0](https://github.com/elichai/better-hex/compare/v1.0.1...v1.1.0) - 2026-11-24

### Added

- `hex!` for compile-time byte arrays from adjacent string literals or
  comma-separated const string expressions. Supports mixed-case hex, optional
  `0x` / `0X` prefixes, and CR/LF line endings without allocation or feature flags.
  Its parser is not constant-time; the macro evaluates it only at compile time.

## [1.0.1](https://github.com/elichai/better-hex/compare/v1.0.0...v1.0.1) - 2026-06-23

### Added

- *(hex_str)* [**breaking**] make HexStr::const_decode infallible

### Other

- fail-fast on clippy — drop continue-on-error and the aggregate gate
- lint the benches by enabling bench features in the all-targets step
- fold per-target clippy into one multi-target feature powerset
- use cargo-hack feature powerset for clippy; trim test matrix
- lint cross targets with --lib instead of installing cross gcc
- collapse clippy matrix into one sequential job; fix aarch64 toolchain
- run clippy on all supported targets
- Make `Error: core::error::Error` impl unconditional
- Add Tier 1 lint policy (Cargo.toml [lints] + lib-scoped no_std hygiene)
- Accept `impl AsRef<[u8]>` for byte inputs across encode/decode/check
- Add pre-commit hook mirroring CI fmt + clippy
- *(exhaustive)* cover HexStr::const_decode across sizes under Miri
- *(cargo)* add repository, keywords, and categories metadata
- align release-plz workflow with upstream quickstart
