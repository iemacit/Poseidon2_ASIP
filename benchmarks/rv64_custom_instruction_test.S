.section .text
.globl _start

_start:
    # P2LOAD  - funct3 = 000
    .insn r 0x0b, 0, 0, a0, a1, a2

    # P2CFG   - funct3 = 001
    .insn r 0x0b, 1, 0, a0, a1, a2

    # P2START - funct3 = 010
    .insn r 0x0b, 2, 0, a0, a1, a2

    # P2WAIT  - funct3 = 011
    .insn r 0x0b, 3, 0, a0, a1, a2

    # P2READ  - funct3 = 100
    .insn r 0x0b, 4, 0, a0, a1, a2

    ret
