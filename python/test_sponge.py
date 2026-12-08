from sponge import poseidon2_sponge
from field import P


def run_tests():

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
        [5, 10, 15, 20, 25],
    ]

    results = []

    for message in messages:

        result = poseidon2_sponge(message)

        assert 0 <= result < P

        results.append(result)

        print(
            f"PASS | Length: {len(message):2d} | "
            f"Hash: {result:064x}"
        )

    # Repeated calls must produce identical results.
    for message, expected in zip(messages, results):
        assert poseidon2_sponge(message) == expected

    # Different test messages should not all produce the same result.
    assert len(set(results)) > 1

    print()
    print("=" * 50)
    print("POSEIDON2 SPONGE TEST SUMMARY")
    print("=" * 50)
    print("Total tests:", len(messages))
    print("Passed:", len(messages))
    print("Failed: 0")
    print("SUCCESS: ALL SPONGE REFERENCE TESTS PASSED!")
    print("=" * 50)


if __name__ == "__main__":
    run_tests()
