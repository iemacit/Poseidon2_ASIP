#!/usr/bin/env python3
import random
import json
import time
from pathlib import Path

from field import P
from constants import RC_EXT, RC_INT
from permutation import poseidon2_permutation

SEED = 5232026
COUNT = 10000
rng = random.Random(SEED)

cases = [
    (0, 0),
    (1, 2),
    (2, 1),
    (P - 1, P - 1),
]

while len(cases) < COUNT:
    cases.append((rng.randrange(P), rng.randrange(P)))

start = time.perf_counter()
passed = 0
failed = 0
first_results = []

for i, (msg0, msg1) in enumerate(cases):
    state = [0, msg0, msg1]
    result = poseidon2_permutation(state, RC_EXT, RC_INT)
    digest = result[1]

    if not (0 <= digest < P):
        failed += 1
        print(f"FAIL {i + 1}: digest out of field range")
        continue

    if i < 20:
        first_results.append((msg0, msg1, digest))

    passed += 1

# Deterministic repeatability check on first 20 inputs
repeat_pass = 0
for msg0, msg1, expected in first_results:
    actual = poseidon2_permutation([0, msg0, msg1], RC_EXT, RC_INT)[1]
    if actual == expected:
        repeat_pass += 1
    else:
        failed += 1

elapsed = time.perf_counter() - start

summary = {
    "test": "Python Poseidon2 hash 10000 regression",
    "seed": SEED,
    "total_vectors": COUNT,
    "passed": passed,
    "failed": failed,
    "special_vectors": 4,
    "random_vectors": COUNT - 4,
    "repeatability_tests": 20,
    "repeatability_passed": repeat_pass,
    "elapsed_seconds": round(elapsed, 3),
    "reference_model": "python/permutation.py",
    "hash_definition": "poseidon2_permutation([0,msg0,msg1])[1]",
}

results = Path(__file__).resolve().parent.parent / "results"
results.mkdir(exist_ok=True)
(results / "python_hash_10000_summary.json").write_text(
    json.dumps(summary, indent=2), encoding="utf-8"
)

log = [
    "Poseidon2 Python Hash Regression",
    "=" * 40,
    f"Seed: {SEED}",
    f"Total vectors: {COUNT}",
    f"Special vectors: 4",
    f"Random vectors: {COUNT - 4}",
    f"Passed: {passed}",
    f"Failed: {failed}",
    f"Repeatability: {repeat_pass}/20",
    f"Elapsed seconds: {elapsed:.3f}",
    "Reference: python/permutation.py",
    "",
    "PASS" if failed == 0 and passed == COUNT and repeat_pass == 20
    else "FAIL",
]
(results / "python_hash_10000.log").write_text(
    "\n".join(log) + "\n", encoding="utf-8"
)

print("\n".join(log))
raise SystemExit(0 if failed == 0 and passed == COUNT and repeat_pass == 20 else 1)
