import random

P = int(
    "30644e72e131a029b85045b68181585d"
    "2833e84879b9709143e1f593f0000001",
    16
)

LIMB_BITS = 64
LIMB_COUNT = 4
R_BITS = LIMB_BITS * LIMB_COUNT
R = 1 << R_BITS
R_MASK = R - 1

N0 = (-pow(P, -1, 1 << LIMB_BITS)) % (1 << LIMB_BITS)
N_PRIME = (-pow(P, -1, R)) % R

R_MOD_P = R % P
R2_MOD_P = (R * R) % P


def montgomery_reduce(t):
    """Compute t * R^(-1) mod P."""
    if t < 0 or t >= R * P:
        raise ValueError("Montgomery input is outside the supported range")

    m = (t * N_PRIME) & R_MASK
    u = (t + m * P) >> R_BITS

    if u >= P:
        u -= P

    return u


def to_montgomery(x):
    """Convert a normal field element into Montgomery form."""
    if not 0 <= x < P:
        raise ValueError("Input must be in the range [0, P)")

    return (x * R) % P


def from_montgomery(x):
    """Convert a Montgomery element into normal form."""
    return montgomery_reduce(x)


def montgomery_mul(a, b):
    """Multiply two Montgomery-form field elements."""
    if not 0 <= a < P or not 0 <= b < P:
        raise ValueError("Inputs must be in the range [0, P)")

    return montgomery_reduce(a * b)


def test_basic():
    a = to_montgomery(2)
    b = to_montgomery(3)

    result = from_montgomery(montgomery_mul(a, b))

    assert result == 6
    print("Basic multiplication test passed!")


def test_boundary():
    values = [
        0,
        1,
        2,
        P - 1,
        P - 2,
        P // 2
    ]

    for a in values:
        for b in values:
            am = to_montgomery(a)
            bm = to_montgomery(b)

            result = from_montgomery(montgomery_mul(am, bm))

            expected = (a * b) % P
            assert result == expected

    print("Boundary multiplication tests passed!")


def test_random():
    rng = random.Random(523)

    for _ in range(1000):
        a = rng.randrange(P)
        b = rng.randrange(P)

        am = to_montgomery(a)
        bm = to_montgomery(b)

        result = from_montgomery(montgomery_mul(am, bm))

        expected = (a * b) % P
        assert result == expected

    print("1000 random multiplication tests passed!")


def test_constants():
    assert (P * N0 + 1) % (1 << 64) == 0
    assert (P * N_PRIME + 1) % R == 0
    assert R_MOD_P == R % P
    assert R2_MOD_P == (R * R) % P

    print(f"N0      = {N0:016X}")
    print(f"R mod P = {R_MOD_P:064X}")
    print(f"R2 mod P= {R2_MOD_P:064X}")
    print("Montgomery constants test passed!")


if __name__ == "__main__":
    test_constants()
    test_basic()
    test_boundary()
    test_random()

    print("All Montgomery tests passed!")

