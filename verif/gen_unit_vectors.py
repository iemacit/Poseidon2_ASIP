"""Golden model (Python integers, written from the field definition) and vector generator."""
import random
P = 21888242871839275222246405745257275088548364400416034343698204186575808495617
R = 1 << 256
RINV = pow(R, -1, P)
NINV = (-pow(P, -1, R)) % R
N = 100000
NM = 10000
rng = random.Random(5232026)
E = [0, 1, 2, P - 2, P - 1, P // 2, P // 2 + 1]

def pairs(n):
    c = [(a, b) for a in E for b in E]
    while len(c) < n:
        a = rng.randrange(P)
        b = rng.choice([rng.randrange(P), a, P - a if a else 0])  if len(c) % 100 == 0 else rng.randrange(P)
        c.append((a, b))
    return c

for name, n, f in [("add", N, lambda a, b: (a + b) % P),
                   ("sub", N, lambda a, b: (a - b) % P),
                   ("mont", NM, lambda a, b: a * b * RINV % P)]:
    with open(f"verif/{name}.hex", "w") as out:
        for a, b in pairs(n):
            out.write("%064x\n%064x\n%064x\n" % (a, b, f(a, b)))
