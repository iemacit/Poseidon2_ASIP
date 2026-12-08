
from field import (
    P, fadd, fsub, fmul,
    fpow, sbox5, to_limbs, from_limbs
)

def test_field():
    a = 123456789
    b = 987654321

    assert fadd(a, b) == (a + b) % P
    assert fsub(a, b) == (a - b) % P
    assert fmul(a, b) == (a * b) % P

    assert fpow(a, 5) == sbox5(a)

    assert fadd(P - 1, 1) == 0
    assert fsub(0, 1) == P - 1

    value = P - 1
    assert from_limbs(to_limbs(value)) == value

    print("All field tests passed!")


if __name__ == "__main__":
    test_field()
