module poseidon2_partial_round (
    input  wire [253:0] x0,
    input  wire [253:0] x1,
    input  wire [253:0] x2,

    input  wire [253:0] rc0,

    output wire [253:0] y0,
    output wire [253:0] y1,
    output wire [253:0] y2
);

    wire [253:0] added0;
    wire [253:0] sbox0;

    field_add add_rc (
        .a(x0),
        .b(rc0),
        .result(added0)
    );

    poseidon2_sbox sbox_unit (
        .x(added0),
        .result(sbox0)
    );

    poseidon2_internal_linear linear_layer (
        .x0(sbox0),
        .x1(x1),
        .x2(x2),
        .y0(y0),
        .y1(y1),
        .y2(y2)
    );

endmodule
