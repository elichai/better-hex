"""Compare release SIMD assembly with the reviewed snapshots in tests/codegen."""

import argparse
import ast
import difflib
import re
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path("tests/codegen")
TARGETS = [
    ("x86_64-unknown-linux-gnu", "x86", ("_ssse3", "_avx2", "_avx512"), ["-Cllvm-args=-x86-asm-syntax=intel"]),
    ("aarch64-unknown-linux-gnu", "neon", ("",), []),
    ("wasm32-unknown-unknown", "wasm", ("",), ["-Ctarget-feature=+simd128"]),
]


def build(target, flags):
    # Request a fresh output file so a stale build cannot satisfy a check.
    with TemporaryDirectory() as tmp:
        out = Path(tmp) / "lib.s"
        subprocess.run([
            "cargo", "rustc", "--locked", "--release", "--lib", "--target", target,
            "--features", "_bench_internals", "--", "-Ccodegen-units=1",
            "-Csymbol-mangling-version=v0", f"--emit=asm={out}", *flags,
        ], check=True)
        return out.read_text()


def constant(asm, label):
    # Render lookup tables and shuffle masks in memory order, 16 bytes per row.
    # Both native targets are little-endian. Fail on unfamiliar data directives.
    data = bytearray()
    _, found, tail = asm.partition(f"\n{label}:\n")
    if not found:
        raise ValueError(f"Missing constant {label}")
    for line in tail.splitlines():
        if not line.startswith("\t.") or line.startswith(("\t.section", "\t.p2align", "\t.size")):
            break
        kind, value = line.split(maxsplit=1)
        if kind == ".ascii":
            data += ast.literal_eval("b" + value)
        elif kind == ".zero":
            count, _, fill = value.partition(",")
            data += bytes([int(fill or 0)]) * int(count)
        else:
            size = {".byte": 1, ".short": 2, ".long": 4, ".quad": 8}[kind]
            data += int(value).to_bytes(size, "little")
    if not data:
        raise ValueError(f"Empty constant {label}")
    return "".join("    .byte " + ", ".join(map(str, data[i:i + 16])) + "\n" for i in range(0, len(data), 16))


def snapshot(asm, module, name):
    # Rust v0 symbol suffix. Wasm has no .size on functions.
    suffix = f"7backend{len(module)}{module}{len(name)}{name}"
    symbols = re.findall(rf"^(_R\w*{suffix}):$", asm, re.M)
    if len(symbols) != 1:
        raise ValueError(f"Expected one symbol for {module}::{name}, found {len(symbols)}")
    symbol = symbols[0]
    end = "\tend_function" if module == "wasm" else ".Lfunc_end"
    lines = []
    for line in asm.split(f"\n{symbol}:\n", 1)[1].splitlines():
        if line.startswith(end):
            if module == "wasm":
                lines.append("    end_function")
            break
        if line.startswith(("\t.section", "_R")):
            raise ValueError(f"Missing function boundary for {name}")
        if line.startswith("\t.cfi_"):
            continue
        if line.startswith("\t"):
            op, _, operands = line.strip().partition("\t")
            line = f"    {op.strip():<15} {operands}".rstrip()
        lines.append(line)
    else:
        raise ValueError(f"Missing function boundary for {name}")

    body = "\n".join(lines).replace(symbol, name) + "\n"
    if re.search(r"panic_bounds_check|slice_(start|end)_index_len_fail|slice_index_fail", body):
        raise SystemExit(f"{module}::{name} retained a bounds panic path")
    # Remove LLVM's file-wide function numbers and anonymous data hashes.
    body = re.sub(r"\.LBB\d+_", ".LBB", body)
    labels = re.findall(r"\.LCPI\d+_\d+|\.Lanon\.[0-9a-f]+\.\d+", body)
    tables = []
    for i, label in enumerate(dict.fromkeys(labels)):
        body = re.sub(re.escape(label) + r"\b", f".LC{i}", body)
        tables.append(f"\n.LC{i}:\n" + constant(asm, label))
    syntax = ".intel_syntax noprefix\n" if module == "x86" else ""
    return f"{syntax}{name}:\n{body}" + "".join(tables)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bless", action="store_true", help="rewrite snapshots for review with git diff")
    args = parser.parse_args()
    changed = False
    for target, module, suffixes, flags in TARGETS:
        asm = build(target, flags)
        directory = ROOT / target.split("-")[0]
        for op in ("encode", "decode", "check"):
            for suffix in suffixes:
                name = op + suffix
                path = directory / f"{name}.s"
                actual = snapshot(asm, module, name)
                expected = path.read_text() if path.exists() else ""
                if actual == expected:
                    print(f"ok {path}")
                elif args.bless:
                    directory.mkdir(parents=True, exist_ok=True)
                    path.write_text(actual)
                    print(f"updated {path}")
                else:
                    changed = True
                    sys.stdout.writelines(difflib.unified_diff(
                        expected.splitlines(True), actual.splitlines(True), f"a/{path}", f"b/{path}",
                    ))
    if changed:
        raise SystemExit("Review the assembly diff. To update: python3 scripts/check-codegen.py --bless")


if __name__ == "__main__":
    main()
