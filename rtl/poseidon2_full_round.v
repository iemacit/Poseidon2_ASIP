module poseidon2_full_round (
    input  wire [253:0] x0,
    input  wire [253:0] x1,
    input  wire [253:0] x2,

    input  wire [253:0] rc0,
    input  wire [253:0] rc1,
    input  wire [253:0] rc2,

    output wire [253:0] y0,
    output wire [253:0] y1,
    output wire [253:0] y2
);

    wire [253:0] added0;
    wire [253:0] added1;
    wire [253:0] added2;

    wire [253:0] sbox0;
    wire [253:0] sbox1;
    wire [253:0] sbox2;

    field_add add_rc0 (
        .a(x0), .b(rc0), .result(added0)
    );

    field_add add_rc1 (
        .a(x1), .b(rc1), .result(added1)
    );

    field_add add_rc2 (
        .a(x2), .b(rc2), .result(added2)
    );

    poseidon2_sbox sbox_unit0 (
        .x(added0), .result(sbox0)
    );

    poseidon2_sbox sbox_unit1 (
        .x(added1), .result(sbox1)
    );

    poseidon2_sbox sbox_unit2 (
        .x(added2), .result(sbox2)
    );

    poseidon2_external_linear linear_layer (
        .x0(sbox0),
        .x1(sbox1),
        .x2(sbox2),
        .y0(y0),
        .y1(y1),
        .y2(y2)
    );

endmodule
