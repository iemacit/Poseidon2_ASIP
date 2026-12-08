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
    / "poseidon2_hash_random_vectors.hex"
)

test_inputs = [
    [0, 0],
    [1, 2],
    [2, 1],
    [P - 1, P - 1],
]

for _ in range(96):
    test_inputs.append([
        random.randrange(P),
        random.randrange(P)
    ])

with open(OUTPUT_FILE, "w") as f:
    for msg0, msg1 in test_inputs:
        state = [0, msg0, msg1]
        result = poseidon2_permutation(state, RC_EXT, RC_INT)
        expected_hash = result[1]

        f.write(f"{msg0:064x}\n")
        f.write(f"{msg1:064x}\n")
        f.write(f"{expected_hash:064x}\n")

print("Poseidon2 Hash test vectors generated!")
print("Total tests:", len(test_inputs))
print("Special tests: 4")
print("Random tests: 96")
print("Total hexadecimal values:", len(test_inputs) * 3)
print("Output:", OUTPUT_FILE)
