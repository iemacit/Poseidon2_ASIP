from field import P
from constants import RC_EXT, RC_INT
from permutation import poseidon2_permutation

EXPECTED = [
    int('0bb61d24daca55eebcb1929a82650f328134334da98ea4f847f760054f4a3033', 16),
    int('303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570', 16),
    int('1ed25194542b12eef8617361c3ba7c52e660b145994427cc86296242cf766ec8', 16)
]

def test_reference_vector():
    result = poseidon2_permutation([0, 1, 2], RC_EXT, RC_INT)
    assert result == EXPECTED, 'Poseidon2 reference vector mismatch!'
    print('Reference vector test passed!')

def test_output_range():
    result = poseidon2_permutation([0, 1, 2], RC_EXT, RC_INT)
    assert len(result) == 3
    assert all(0 <= x < P for x in result)
    print('Output range test passed!')

if __name__ == '__main__':
    test_reference_vector()
    test_output_range()
    print('All Poseidon2 tests passed!')
