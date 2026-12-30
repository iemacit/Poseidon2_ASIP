import random
from pathlib import Path
from montgomery import P, montgomery_mul

SEED = 523
TOTAL_TESTS = 10_000

OUTPUT_FILE = (
    Path(__file__).resolve().parent.parent
    / "rtl" / "testbench" / "montgomery_vectors.hex"
)

rng = random.Random(SEED)

# Sınır durumları
edge_values = [0, 1, 2, P // 2, P - 2, P - 1]
test_inputs = [
    (a, b)
    for a in edge_values
    for b in edge_values
]

# Kalan testler deterministik rastgele
while len(test_inputs) < TOTAL_TESTS:
    test_inputs.append((rng.randrange(P), rng.randrange(P)))

with OUTPUT_FILE.open("w", encoding="ascii") as f:
    for a, b in test_inputs:
        expected = montgomery_mul(a, b)
        f.write(f"{a:064x}\n")
        f.write(f"{b:064x}\n")
        f.write(f"{expected:064x}\n")

print(f"Montgomery vectors generated: {len(test_inputs)}")
print(f"Edge cases: {len(edge_values) ** 2}")
print(f"Random cases: {TOTAL_TESTS - len(edge_values) ** 2}")
print(f"Seed: {SEED}")
print(f"Hex values: {TOTAL_TESTS * 3}")
print(f"Output: {OUTPUT_FILE}")
