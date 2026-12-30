import random
from montgomery import P, montgomery_mul

random.seed(523)

OUTPUT_FILE = r"..\rtl\testbench\montgomery_vectors.hex"

with open(OUTPUT_FILE, "w") as f:
    for _ in range(100):
        a = random.randrange(P)
        b = random.randrange(P)

        expected = montgomery_mul(a, b)

        f.write(f"{a:064x}\n")
        f.write(f"{b:064x}\n")
        f.write(f"{expected:064x}\n")

print("100 Montgomery test vector generated!")
print(f"Output: {OUTPUT_FILE}")
