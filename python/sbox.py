from field import fmul

def poseidon2_sbox(x: int) -> int:
    x2 = fmul(x, x)
    x4 = fmul(x2, x2)
    return fmul(x4, x)
