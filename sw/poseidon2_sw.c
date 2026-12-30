/* Software-only Poseidon2 sponge (BN254, t=3) for RV64IM, Montgomery CIOS on 4x64-bit limbs. */
typedef unsigned long long u64;
typedef unsigned __int128 u128;
typedef struct { u64 v[4]; } fe0;
typedef u64 fe[4];
#include "data.h"

static void reduce(u64 *r, const u64 *t, u64 hi) {
    u64 d[4], borrow = 0;
    for (int i = 0; i < 4; i++) {
        u128 x = (u128)t[i] - P_[i] - borrow;
        d[i] = (u64)x; borrow = (u64)(x >> 64) & 1;
    }
    int use = hi || !borrow;
    for (int i = 0; i < 4; i++) r[i] = use ? d[i] : t[i];
}
static void add(u64 *r, const u64 *a, const u64 *b) {
    u64 t[4]; u128 c = 0;
    for (int i = 0; i < 4; i++) { c += (u128)a[i] + b[i]; t[i] = (u64)c; c >>= 64; }
    reduce(r, t, (u64)c);
}
static __attribute__((noinline)) void mul(u64 *r, const u64 *a, const u64 *b) {
    u64 t[6] = {0};
    for (int i = 0; i < 4; i++) {
        u128 c = 0;
        for (int j = 0; j < 4; j++) { c += (u128)a[j] * b[i] + t[j]; t[j] = (u64)c; c >>= 64; }
        c += t[4]; t[4] = (u64)c; t[5] = (u64)(c >> 64);
        u64 m = t[0] * NINV;
        c = ((u128)m * P_[0] + t[0]) >> 64;
        for (int j = 1; j < 4; j++) { c += (u128)m * P_[j] + t[j]; t[j - 1] = (u64)c; c >>= 64; }
        c += t[4]; t[3] = (u64)c; t[4] = t[5] + (u64)(c >> 64);
    }
    reduce(r, t, t[4]);
}
static void sbox(u64 *x) { fe x2, x4; mul(x2, x, x); mul(x4, x2, x2); mul(x, x4, x); }
static void external(fe s[3]) {
    fe sum; add(sum, s[0], s[1]); add(sum, sum, s[2]);
    for (int i = 0; i < 3; i++) add(s[i], s[i], sum);
}
static void internal(fe s[3]) {
    fe sum; add(sum, s[0], s[1]); add(sum, sum, s[2]);
    add(s[0], s[0], sum); add(s[1], s[1], sum);
    add(s[2], s[2], s[2]); add(s[2], s[2], sum);
}
static void permute(fe s[3]) {
    external(s);
    for (int r = 0; r < 64; r++) {
        if (r < 4 || r >= 60) {
            int k = r < 4 ? r : r - 56;
            for (int i = 0; i < 3; i++) { add(s[i], s[i], RCE[k][i]); sbox(s[i]); }
            external(s);
        } else {
            add(s[0], s[0], RCI[r - 4]); sbox(s[0]);
            internal(s);
        }
    }
}
static __attribute__((noinline)) void hash(const fe *msg, int n, u64 *out) {
    fe s[3] = {{0}}, m;
    const fe one_plain = {1}, zero = {0};
    int padded = (n + 2) / 2 * 2;
    for (int i = 0; i < padded; i++) {
        const u64 *src = i < n ? msg[i] : i == n ? one_plain : zero;
        mul(m, src, R2);
        add(s[1 + (i & 1)], s[1 + (i & 1)], m);
        if (i & 1) permute(s);
    }
    mul(out, s[1], one_plain);
}
static long sys(long n, long a, long b, long c) {
    register long a7 asm("a7") = n, a0 asm("a0") = a, a1 asm("a1") = b, a2 asm("a2") = c;
    asm volatile("ecall" : "+r"(a0) : "r"(a7), "r"(a1), "r"(a2) : "memory");
    return a0;
}
void _start(void) {
    static u64 out[4];
    for (volatile int i = 0; i < REPS; i++) hash(MSG, N, out);
    sys(64, 1, (long)out, 32);
    sys(93, 0, 0, 0);
}
