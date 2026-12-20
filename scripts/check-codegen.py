"""Check optimized SIMD kernels with the CI toolchain. Run from the repository root."""

import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


def build(target, out, *flags):
    # Use a new output path each time so an old artifact cannot satisfy a check.
    subprocess.run([
        "cargo", "rustc", "--locked", "--release", "--lib", "--target", target,
        "--features", "_bench_internals", "--", "-Ccodegen-units=1",
        "-Csymbol-mangling-version=v0", f"--emit=asm={out}", *flags,
    ], check=True)
    return out.read_text()


def check(asm, module, name, instruction):
    # Match one Rust v0 symbol, ignoring the crate hash and register allocation.
    suffix = f"7backend{len(module)}{module}{len(name)}{name}"
    match = re.search(rf"^_R\w*{suffix}:\n(.*?)^\s*\.size\s", asm, re.M | re.S)
    if not match:
        raise SystemExit(f"Missing assembly for {module}::{name}")
    body = match[1]
    if not re.search(rf"^\s*{instruction}", body, re.M):
        raise SystemExit(f"{module}::{name} missing expected SIMD pattern {instruction}")
    if re.search(r"panic_bounds_check|slice_(start|end)_index_len_fail|slice_index_fail", body):
        raise SystemExit(f"{module}::{name} retained a bounds panic path")
    print(f"ok {module}::{name}")


with TemporaryDirectory() as tmp:
    root = Path(tmp)
    x86 = build("x86_64-unknown-linux-gnu", root / "x86.s")
    for op in ("encode", "decode", "check"):
        check(x86, "x86", f"{op}_ssse3", r"pshufb\s+.*%xmm")
        check(x86, "x86", f"{op}_avx2", r"vpshufb\s+.*%ymm")
        # Only encoding uses VBMI. BW suffices for decoding and checking.
        pattern = r"vperm[it]2b\s+.*%zmm" if op == "encode" else r"vpshufb\s+.*%zmm"
        check(x86, "x86", f"{op}_avx512", pattern)

    neon = build("aarch64-unknown-linux-gnu", root / "neon.s")
    check(neon, "neon", "encode", r"tbl\s")
    check(neon, "neon", "decode", r"umaxv\s")
    check(neon, "neon", "check", r"uminv\s")

    wasm = build("wasm32-unknown-unknown", root / "wasm.s", "-Ctarget-feature=+simd128")
    check(wasm, "wasm", "encode", r"i8x16\.swizzle\b")
    check(wasm, "wasm", "decode", r"i8x16\.bitmask\b")
    check(wasm, "wasm", "check", r"i8x16\.all_true\b")
