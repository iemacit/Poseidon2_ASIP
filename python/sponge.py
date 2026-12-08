from field import P, fadd
from constants import RC_EXT, RC_INT
from permutation import poseidon2_permutation


RATE = 2
STATE_WIDTH = 3


def poseidon2_sponge(message):
    """
    Project-specific Poseidon2 Sponge.

    State: 3 field elements
    Rate: 2 field elements
    Capacity: 1 field element

    Padding:
        Append one field element equal to 1.
        Append zeros until the message length is divisible by RATE.

    Output:
        state[1]
    """

    state = [0, 0, 0]

    # Normalize message elements to the BN254 field.
    message = [x % P for x in message]

    # Multi-rate padding: append 1, then zero-pad.
    padded_message = message + [1]

    while len(padded_message) % RATE != 0:
        padded_message.append(0)

    # Absorb each two-element block.
    for i in range(0, len(padded_message), RATE):

        block0 = padded_message[i]
        block1 = padded_message[i + 1]

        state[1] = fadd(state[1], block0)
        state[2] = fadd(state[2], block1)

        state = poseidon2_permutation(
            state.copy(),
            RC_EXT,
            RC_INT
        )

    return state[1]


if __name__ == "__main__":

    test_messages = [
        [],
        [1],
        [1, 2],
        [1, 2, 3],
        [1, 2, 3, 4],
        [0, 0],
        [5, 10, 15, 20, 25],
    ]

    print("POSEIDON2 SPONGE REFERENCE TEST")
    print("=" * 60)

    for index, message in enumerate(test_messages):

        result = poseidon2_sponge(message)

        print(f"Test {index + 1}")
        print("Message:", message)
        print("Hash:", f"{result:064x}")
        print("-" * 60)

    print("All Sponge reference tests completed!")
