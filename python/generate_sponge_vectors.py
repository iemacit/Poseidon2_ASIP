import random
from pathlib import Path

from field import P
from sponge import poseidon2_sponge

random.seed(523)

messages = [
    [],
    [0],
    [1],
    [1, 2],
    [2, 1],
    [1, 2, 3],
    [1, 2, 3, 4],
    [0, 0],
    [P - 1],
    [P - 1, P - 1],
    [P - 1] * 16,
]

for length in range(89):
    n = random.randrange(0, 17)
    messages.append([random.randrange(P) for _ in range(n)])

output = (
    Path(__file__).resolve().parent.parent
    / "rtl" / "testbench" / "poseidon2_sponge_vectors.hex"
)

with open(output, "w") as f:
    for message in messages:
        expected = poseidon2_sponge(message)

        f.write(f"{len(message):064x}\n")

        for i in range(16):
            value = message[i] if i < len(message) else 0
            f.write(f"{value:064x}\n")

        f.write(f"{expected:064x}\n")

print("Sponge stress vectors generated!")
print("Total tests:", len(messages))
print("Maximum message length: 16")
print("Values per test: 18")
print("Total hexadecimal values:", len(messages) * 18)
print("Output:", output)
