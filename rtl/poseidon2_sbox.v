module poseidon2_sbox (
    input  wire [253:0] x,
    output wire [253:0] result
);

    wire [253:0] x2;
    wire [253:0] x4;

    field_mul mul1 (
        .a(x),
        .b(x),
        .result(x2)
    );

    field_mul mul2 (
        .a(x2),
        .b(x2),
        .result(x4)
    );

    field_mul mul3 (
        .a(x4),
        .b(x),
        .result(result)
    );

endmodule
