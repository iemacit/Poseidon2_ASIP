import re
from pathlib import Path

source = Path('poseidon2_reference_bn256.rs').read_text(encoding='utf-8')
pattern = r'pub static ref RC3\s*:\s*Vec<Vec<Scalar>>\s*=\s*vec!\[(.*?)\n\s*\];'
match = re.search(pattern, source, re.S)

if not match:
    raise RuntimeError('RC3 tablosu kaynak dosyada bulunamadi.')

hex_values = re.findall(r'from_hex\("0x([0-9a-fA-F]+)"\)', match.group(1))
if len(hex_values) != 192:
    raise RuntimeError(f'192 sabit bekleniyordu, bulunan: {len(hex_values)}')

values = [int(value, 16) for value in hex_values]
rows = [values[i:i+3] for i in range(0, len(values), 3)]

if any(row[1] != 0 or row[2] != 0 for row in rows[4:60]):
    raise RuntimeError('Ic tur sabitlerinin sifir yapisi beklenen gibi degil.')

rc_ext = rows[:4] + rows[60:]
rc_int = [row[0] for row in rows[4:60]]

content = '''from field import P

FIELD_NAME = 'BN254'
STATE_WIDTH = 3
SBOX_EXPONENT = 5
FULL_ROUNDS = 8
PARTIAL_ROUNDS = 56
TOTAL_ROUNDS = FULL_ROUNDS + PARTIAL_ROUNDS

EXTERNAL_MATRIX = [[2, 1, 1], [1, 2, 1], [1, 1, 2]]
INTERNAL_DIAG_M_1 = [1, 1, 2]
INTERNAL_MATRIX = [[2, 1, 1], [1, 2, 1], [1, 1, 3]]

RC_EXT = ''' + repr(rc_ext) + '''
RC_INT = ''' + repr(rc_int) + '''
'''

Path('constants.py').write_text(content, encoding='utf-8')
print('Sabitler basariyla aktarildi!')
print('Dis tur sabitleri:', len(rc_ext), 'x', len(rc_ext[0]))
print('Ic tur sabitleri:', len(rc_int))
