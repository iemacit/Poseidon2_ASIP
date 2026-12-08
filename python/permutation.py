from field import fadd, fmul, P
from sbox import poseidon2_sbox
from constants import EXTERNAL_MATRIX, INTERNAL_DIAG_M_1

def external_linear_layer(state):
    result = []
    for row in EXTERNAL_MATRIX:
        value = 0
        for i in range(3):
            value = fadd(value, fmul(row[i], state[i]))
        result.append(value)
    return result

def internal_linear_layer(state):
    total = sum(state) % P
    return [
        fadd(total, fmul(INTERNAL_DIAG_M_1[i], state[i]))
        for i in range(3)
    ]

def full_round(state, round_constants):
    state = [fadd(state[i], round_constants[i]) for i in range(3)]
    state = [poseidon2_sbox(x) for x in state]
    return external_linear_layer(state)

def partial_round(state, round_constant):
    state[0] = fadd(state[0], round_constant)
    state[0] = poseidon2_sbox(state[0])
    return internal_linear_layer(state)

def poseidon2_permutation(state, rc_ext, rc_int):
    if len(state) != 3:
        raise ValueError('State must contain exactly 3 elements')
    if len(rc_ext) != 8 or any(len(row) != 3 for row in rc_ext):
        raise ValueError('External constants must have shape 8x3')
    if len(rc_int) != 56:
        raise ValueError('Exactly 56 internal constants are required')

    state = [x % P for x in state]
    state = external_linear_layer(state)

    for r in range(4):
        state = full_round(state, rc_ext[r])

    for rc in rc_int:
        state = partial_round(state, rc)

    for r in range(4, 8):
        state = full_round(state, rc_ext[r])

    return state
