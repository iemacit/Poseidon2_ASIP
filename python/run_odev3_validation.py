#!/usr/bin/env python3
"""WSL source-based validation runner for Poseidon2 ASIP."""

from __future__ import annotations
import json
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
BUILD = ROOT / "rtl" / "build" / "wsl"
RESULTS.mkdir(exist_ok=True)
BUILD.mkdir(parents=True, exist_ok=True)

PY_TESTS = [
    "test_field.py",
    "test_permutation.py",
    "test_sponge.py",
    "test_odev3_regression.py",
    "test_hash_10000.py",
]

RTL_TESTS = [
    {
        "name": "field_add_wsl",
        "top": "tb_field_add",
        "sources": [
            "rtl/field_add.v",
            "rtl/testbench/tb_field_add.v",
        ],
    },
    {
        "name": "poseidon2_sponge_wsl",
        "top": "tb_poseidon2_sponge",
        "sources": [
            "rtl/*.v",
            "rtl/testbench/tb_poseidon2_sponge.v",
        ],
    },
    {
        "name": "rv64_compiler_codes_wsl",
        "top": "tb_poseidon2_rv64_compiler_codes",
        "sources": [
            "rtl/*.v",
            "rtl/testbench/tb_poseidon2_rv64_compiler_codes.v",
        ],
    },
]

results = []

def record(label, status, **extra):
    item = {"test": label, "status": status, **extra}
    results.append(item)
    print(f"[{status}] {label}")
    if extra.get("output"):
        print(extra["output"].strip())

def run_python(test):
    label = f"python/{test}"
    start = time.perf_counter()
    proc = subprocess.run(
        [sys.executable, str(ROOT / "python" / test)],
        cwd=ROOT, text=True, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, check=False,
    )
    record(
        label,
        "PASS" if proc.returncode == 0 else "FAIL",
        return_code=proc.returncode,
        elapsed_seconds=round(time.perf_counter() - start, 3),
        output=proc.stdout,
    )

def run_rtl(test, iverilog, vvp):
    label = test["name"]
    output_file = BUILD / f"{label}.vvp"

    sources = []
    for source in test["sources"]:
        if "*" in source:
            sources.extend(
                str(p.relative_to(ROOT))
                for p in sorted(ROOT.glob(source))
            )
        else:
            sources.append(source)

    compile_command = [
        iverilog, "-g2012", "-Wall",
        "-s", test["top"],
        "-o", str(output_file),
        *sources,
    ]

    start = time.perf_counter()
    compile_proc = subprocess.run(
        compile_command, cwd=ROOT, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        check=False,
    )

    if compile_proc.returncode != 0:
        record(
            label + "/compile", "FAIL",
            return_code=compile_proc.returncode,
            output=compile_proc.stdout,
        )
        return

    print(f"[PASS] {label}/compile — WSL source compilation")

    try:
        sim_proc = subprocess.run(
            [vvp, str(output_file)],
            cwd=ROOT, text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            check=False, timeout=1800,
        )
        elapsed = round(time.perf_counter() - start, 3)
        (RESULTS / f"{label}.log").write_text(
            sim_proc.stdout, encoding="utf-8"
        )
        record(
            label,
            "PASS" if sim_proc.returncode == 0 else "FAIL",
            return_code=sim_proc.returncode,
            elapsed_seconds=elapsed,
            output=sim_proc.stdout,
            compile_command=compile_command,
        )
    except subprocess.TimeoutExpired as exc:
        record(
            label, "FAIL",
            reason="Simulation timeout (1800 seconds)",
            output=str(exc),
        )

print("=== Poseidon2 ASIP | WSL Source-Based Validation ===")

iverilog = shutil.which("iverilog")
vvp = shutil.which("vvp")

for test in PY_TESTS:
    run_python(test)

if iverilog and vvp:
    print("\n=== RTL: Compile from source and simulate ===")
    for test in RTL_TESTS:
        run_rtl(test, iverilog, vvp)
else:
    record(
        "RTL regression",
        "SKIP",
        reason="iverilog or vvp not found on PATH",
    )

summary = {
    "project": "Poseidon2_ASIP",
    "validation_runner": "WSL source-based",
    "python_tests": len(PY_TESTS),
    "rtl_tests": len(RTL_TESTS) if iverilog and vvp else 0,
    "passed": sum(x["status"] == "PASS" for x in results),
    "failed": sum(x["status"] == "FAIL" for x in results),
    "skipped": sum(x["status"] == "SKIP" for x in results),
    "legacy_precompiled_vvp_used": False,
    "results": results,
}

(RESULTS / "odev3_validation_summary.json").write_text(
    json.dumps(summary, indent=2), encoding="utf-8"
)

lines = [
    "Poseidon2 ASIP — WSL Source-Based Validation",
    "=" * 48,
]
for item in results:
    lines.append(
        f"{item['status']}: {item['test']}"
        + (f" — {item.get('reason')}" if item.get("reason") else "")
    )

lines += [
    "",
    f"Passed: {summary['passed']}",
    f"Failed: {summary['failed']}",
    f"Skipped: {summary['skipped']}",
    "Legacy Windows .vvp files used: NO",
    "RTL tests are compiled from Verilog source using WSL Icarus Verilog.",
]

(RESULTS / "odev3_validation_summary.txt").write_text(
    "\n".join(lines) + "\n", encoding="utf-8"
)

print("\nSummary saved.")
print(
    f"Passed={summary['passed']} "
    f"Failed={summary['failed']} "
    f"Skipped={summary['skipped']}"
)

sys.exit(1 if summary["failed"] else 0)
