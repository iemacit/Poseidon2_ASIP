"""RV64 software baseline: build, check against the Python model, count retired instructions in QEMU."""
import os, subprocess, sys, random, json
sys.path.insert(0, "python")
from constants import RC_EXT, RC_INT
from field import P
from sponge import poseidon2_sponge
R = 1 << 256
L = lambda x: "{" + ",".join(hex((x >> (64 * i)) & (2**64 - 1)) + "ULL" for i in range(4)) + "}"
os.makedirs("build/sw", exist_ok=True)

def run(msg, reps):
    with open("build/sw/data.h", "w") as h:
        h.write("static const fe P_={%s};\nstatic const u64 NINV=%sULL;\n" % (L(P)[1:-1], hex((-pow(P, -1, 2**64)) % 2**64)))
        h.write("static const fe R2=%s;\n" % L(R * R % P))
        h.write("static const fe RCE[8][3]={%s};\n" % ",".join("{" + ",".join(L(c * R % P) for c in row) + "}" for row in RC_EXT))
        h.write("static const fe RCI[56]={%s};\n" % ",".join(L(c * R % P) for c in RC_INT))
        h.write("#define N %d\n#define REPS %d\nstatic const fe MSG[N]={%s};\n" % (len(msg), reps, ",".join(map(L, msg))))
    subprocess.run("riscv64-linux-gnu-gcc -O2 -march=rv64im -mabi=lp64 -static -nostdlib -ffreestanding -Ibuild/sw sw/poseidon2_sw.c -o build/sw/p", shell=True, check=True)
    out = subprocess.run(["qemu-riscv64", "build/sw/p"], capture_output=True, check=True).stdout
    n = subprocess.run("qemu-riscv64 -one-insn-per-tb -d exec,nochain -D /dev/stderr build/sw/p 2>&1 >/dev/null | grep -c '^Trace'",
                       shell=True, capture_output=True, text=True).stdout
    return int.from_bytes(out, "little"), int(n)

rng, res = random.Random(5232026), []
for size in (1, 2, 4, 8, 16):
    msg = [rng.randrange(P) for _ in range(size)]
    digest, total = run(msg, 1)
    _, empty = run(msg, 0)
    assert digest == poseidon2_sponge(msg), "mismatch"
    sw = total - empty
    hw_cyc = 41859 * (size // 2 + 1) + 3 * 0
    if size == 2: hw_cyc = 83718
    transfer = 29 * size + 33
    hw = hw_cyc + transfer
    res.append(dict(N=size, sw_instructions=sw, hw_cycles=hw_cyc, transfer_instructions=transfer, modelled_speedup=round(sw / hw, 3)))
    print(res[-1], flush=True)
for k in range(50):
    msg = [rng.randrange(P) for _ in range(rng.randint(1, 16))]
    assert run(msg, 1)[0] == poseidon2_sponge(msg), "mismatch"
print("digest check: 55/55 match")
json.dump(res, open("results/sw_baseline.json", "w"), indent=2)
