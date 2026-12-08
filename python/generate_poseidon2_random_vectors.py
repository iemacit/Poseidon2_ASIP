import random
from pathlib import Path

from field import P
from constants import RC_EXT, RC_INT
from permutation import poseidon2_permutation

random.seed(523)

OUTPUT_FILE = (
    Path(__file__).resolve().parent.parent
    / "rtl"
    / "testbench"
    / "poseidon2_random_vectors.hex"
)

test_inputs = [
    [0, 0, 0],
    [1, 1, 1],
    [P - 1, P - 1, P - 1],
    [0, 1, 2],
]

for _ in range(96):
    test_inputs.append([
        random.randrange(P),
        random.randrange(P),
        random.randrange(P)
    ])

with open(OUTPUT_FILE, "w") as f:
    for index, inputs in enumerate(test_inputs):

        expected = poseidon2_permutation(
            inputs.copy(),
            RC_EXT,
            RC_INT
        )

        values = inputs + expected

        for value in values:
            f.write(f"{value:064x}\n")

print("Poseidon2 test vectors generated!")
print("Total tests:", len(test_inputs))
print("Special tests: 4")
print("Random tests: 96")
print("Values per test: 6")
print("Total hexadecimal values:", len(test_inputs) * 6)
print("Output:", OUTPUT_FILE)
