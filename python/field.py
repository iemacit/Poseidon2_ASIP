
# field.py
# BN254 Scalar Field Arithmetic

P = 21888242871839275222246405745257275088548364400416034343698204186575808495617

def fadd(a: int, b: int) -> int:
    """Finite-field addition."""
    return (a + b) % P


def fsub(a: int, b: int) -> int:
    """Finite-field subtraction."""
    return (a - b) % P


def fmul(a: int, b: int) -> int:
    """Finite-field multiplication."""
    return (a * b) % P


def fpow(a: int, exponent: int) -> int:
    """Finite-field exponentiation."""
    return pow(a, exponent, P)


def sbox5(x: int) -> int:
    """Poseidon2 x^5 S-box."""
    x2 = fmul(x, x)
    x4 = fmul(x2, x2)
    return fmul(x4, x)


def to_limbs(x: int):
    """Convert field element to four 64-bit words."""
    x %= P
    mask = (1 << 64) - 1

    return [
        (x >> (64 * i)) & mask
        for i in range(4)
    ]


def from_limbs(limbs):
    """Convert four 64-bit words to an integer."""
    if len(limbs) != 4:
        raise ValueError("Exactly four limbs are required")

    x = sum(
        limb << (64 * i)
        for i, limb in enumerate(limbs)
    )

    if any(limb < 0 or limb >= (1 << 64) for limb in limbs):
        raise ValueError("Each limb must be an unsigned 64-bit value")

    if x >= P:
        raise ValueError("Non-canonical field element")

    return x
