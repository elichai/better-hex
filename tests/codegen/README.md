# SIMD assembly

Each link opens the complete instruction listing for one optimized kernel.
The x86-64 files use Intel syntax.

| Backend | Encode | Decode | Check |
| --- | --- | --- | --- |
| SSSE3 | [encode](x86_64/encode_ssse3.s) | [decode](x86_64/decode_ssse3.s) | [check](x86_64/check_ssse3.s) |
| AVX2 | [encode](x86_64/encode_avx2.s) | [decode](x86_64/decode_avx2.s) | [check](x86_64/check_avx2.s) |
| AVX-512 | [encode (VBMI)](x86_64/encode_avx512.s) | [decode (BW)](x86_64/decode_avx512.s) | [check (BW)](x86_64/check_avx512.s) |
| NEON | [encode](aarch64/encode.s) | [decode](aarch64/decode.s) | [check](aarch64/check.s) |
| Wasm SIMD128 | [encode](wasm32/encode.s) | [decode](wasm32/decode.s) | [check](wasm32/check.s) |

## Reading a diff

Start with [the AVX2 encoder](x86_64/encode_avx2.s). In the loop at
`.LBB5`, `vpermq` loads 32 bytes in qword order 0, 2, 1, 3. After two
`vpshufb` lookups, the lane-local unpacks interleave the digits in order
for two consecutive 32-byte stores.
The loop subtracts 32 from the remaining length in `rdx` and repeats while
more than 31 bytes remain. Follow the fallthrough to inspect the tail.

When reviewing a change, check what feeds each new branch and memory address.
Look for new calls, spills, narrower vector operations and changes to the
shuffle masks. A compiler upgrade can also change register allocation or
instruction selection without changing behavior.

## Reproducing the snapshots

From the repository root, use the CI compiler with no custom Rust flags.

```sh
rustup toolchain install 1.100.1 --profile minimal
rustup target add --toolchain 1.100.1 x86_64-unknown-linux-gnu aarch64-unknown-linux-gnu wasm32-unknown-unknown
RUSTUP_TOOLCHAIN=1.100.1 python3 scripts/check-codegen.py
```

The check prints a unified diff and exits unsuccessfully on a mismatch.
To propose an intentional change, run the following and include the reviewed
snapshot changes in the same PR as the source or compiler update.

```sh
RUSTUP_TOOLCHAIN=1.100.1 python3 scripts/check-codegen.py --bless
git diff -- tests/codegen
```

The [script](../../scripts/check-codegen.py) uses `cargo rustc --release`
with `_bench_internals` to expose the backend functions and one codegen unit.
It cross-compiles Wasm with `+simd128`. No emulator is required.
It shortens symbol and label names, aligns operands, omits unwind metadata
and prints referenced constants in memory order after the instructions.
Known bounds-panic calls fail even with `--bless`.

The snapshots cover these function bodies for this build. Inlining into a
caller or using a different compiler or target CPU can produce other code.
The check does not execute the kernels or prove constant-time behavior.
Keep the functional tests and Valgrind checks for runtime coverage.
