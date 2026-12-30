import json
import random
import time
from pathlib import Path
from field import P
from sponge import poseidon2_sponge

SEED = 5232026
COUNT = 1000

def main():
    rng = random.Random(SEED)
    cases = [
        ("empty", []),
        ("single_zero", [0]),
        ("single_one", [1]),
        ("single_p_minus_1", [P - 1]),
        ("two_zero", [0, 0]),
        ("two_ordered", [1, 2]),
        ("two_reversed", [2, 1]),
        ("sixteen_zeros", [0] * 16),
        ("sixteen_p_minus_1", [P - 1] * 16),
        ("normalization_negative", [-1, -2, -3]),
        ("normalization_overflow", [P, P + 1, 2 * P + 9]),
    ]
    for i in range(COUNT):
        n = rng.randint(1, 16)
        cases.append((f"random_{i:04d}_n{n}", [rng.randrange(P) for _ in range(n)]))

    start = time.perf_counter()
    seen = set()
    for name, msg in cases:
        digest = poseidon2_sponge(msg)
        assert isinstance(digest, int), f"{name}: digest type"
        assert 0 <= digest < P, f"{name}: digest outside field"
        digest2 = poseidon2_sponge(msg)
        assert digest == digest2, f"{name}: non-deterministic result"
        seen.add(digest)
    elapsed = time.perf_counter() - start

    result = {
        "suite": "Odev3 Python sponge edge + deterministic randomized regression",
        "seed": SEED,
        "random_vectors": COUNT,
        "edge_cases": len(cases) - COUNT,
        "total_vectors": len(cases),
        "checks_per_vector": ["digest is integer", "digest in [0,p)", "repeatability"],
        "passed": len(cases),
        "failed": 0,
        "unique_digests": len(seen),
        "elapsed_seconds": round(elapsed, 3),
        "scope": "Python reference-model software test; not RTL, CPU, FPGA or physical performance measurement"
    }
    out = Path(__file__).resolve().parents[1] / "results" / "odev3_python_regression.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    print("PASS: ODEV3 PYTHON REGRESSION")

if __name__ == "__main__":
    main()
