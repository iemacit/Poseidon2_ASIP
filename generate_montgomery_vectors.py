import random
from pathlib import Path

from montgomery import P, to_montgomery, montgomery_mul, from_montgomery

rng = random.Random(20261202)

boundary_values = [
    0,
    1,
    2,
    3,
    P - 1,
    P - 2,
    P // 2,
    P // 3,
]

vectors = []

# ?lk 8 test: s?n?r de?erleri
for i, a in enumerate(boundary_values):
    b = boundary_values[(i + 3) % len(boundary_values)]
    vectors.append((a, b))

# Kalan 92 test: tekrarlanabilir rastgele de?erler
for _ in range(92):
    a = rng.randrange(P)
    b = rng.randrange(P)
    vectors.append((a, b))

a_values = []
b_values = []
expected_values = []

for a, b in vectors:
    am = to_montgomery(a)
    bm = to_montgomery(b)

    expected = montgomery_mul(am, bm)

    # Python sonucunu normal mod?ler ?arp?mla ayr?ca do?rula
    assert from_montgomery(expected) == (a * b) % P

    a_values.append(am)
    b_values.append(bm)
    expected_values.append(expected)

output_dir = Path(__file__).resolve().parent.parent / "rtl" / "testbench"
output_dir.mkdir(parents=True, exist_ok=True)

files = {
    "montgomery_a.mem": a_values,
    "montgomery_b.mem": b_values,
    "montgomery_expected.mem": expected_values,
}

for filename, values in files.items():
    path = output_dir / filename
    path.write_text(
        "".join(f"{value:064x}\n" for value in values),
        encoding="ascii"
    )
    print(f"Generated: {path}")

print(f"Total test vectors: {len(vectors)}")
print("Python reference verification passed!")
