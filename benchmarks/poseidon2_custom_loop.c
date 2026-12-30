#include <stdint.h>

/*
 * Poseidon2 RV64 custom instruction interface.
 * BN254 scalar field elements are transferred as four 64-bit limbs.
 * Input layout: input[element_index * 4 + limb_index].
 * Maximum message length: 16 field elements.
 * Each input element must be a canonical BN254 scalar.
 * Output contains four 64-bit limbs.
 */

void poseidon2_custom_loop(
    const uint64_t *input,
    uint64_t length,
    uint64_t *output
) {
    /* Validate pointers and message length. */
    if (input == 0 || output == 0 || length == 0 || length > 16) {
        return;
    }

    /* P2LOAD: transfer four limbs for each field element. */
    for (uint64_t i = 0; i < length; i++) {
        for (uint64_t chunk = 0; chunk < 4; chunk++) {
            uint64_t data = input[i * 4 + chunk];
            uint64_t meta = i | (chunk << 8);

            __asm__ volatile (
                ".insn r 0x0b, 0, 0, x0, %0, %1"
                :
                : "r"(data), "r"(meta)
                : "memory"
            );
        }
    }

    /* P2CFG: configure message length. */
    __asm__ volatile (
        ".insn r 0x0b, 1, 0, x0, %0, x0"
        :
        : "r"(length)
        : "memory"
    );

    /* P2START: start the accelerator. */
    __asm__ volatile (
        ".insn r 0x0b, 2, 0, x0, x0, x0"
        :
        :
        : "memory"
    );

    /* P2WAIT: wait for accelerator completion. */
    __asm__ volatile (
        ".insn r 0x0b, 3, 0, x0, x0, x0"
        :
        :
        : "memory"
    );

    /* P2READ: retrieve four output limbs. */
    for (uint64_t chunk = 0; chunk < 4; chunk++) {
        uint64_t value;

        __asm__ volatile (
            ".insn r 0x0b, 4, 0, %0, %1, x0"
            : "=&r"(value)
            : "r"(chunk)
            : "memory"
        );

        output[chunk] = value;
    }
}
