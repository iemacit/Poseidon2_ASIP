module poseidon2_round_unit (
    input wire [253:0] x0,
    input wire [253:0] x1,
    input wire [253:0] x2,

    input wire [253:0] rc0,
    input wire [253:0] rc1,
    input wire [253:0] rc2,

    input wire is_partial,

    output wire [253:0] y0,
    output wire [253:0] y1,
    output wire [253:0] y2
);

    wire [253:0] added0, added1, added2;
    wire [253:0] sbox0, sbox1, sbox2;

    wire [253:0] external0, external1, external2;
    wire [253:0] internal0, internal1, internal2;

    field_add add0 (
        .a(x0),
        .b(rc0),
        .result(added0)
    );

    field_add add1 (
        .a(x1),
        .b(rc1),
        .result(added1)
    );

    field_add add2 (
        .a(x2),
        .b(rc2),
        .result(added2)
    );

    poseidon2_sbox sbox_unit0 (
        .x(added0),
        .result(sbox0)
    );

    poseidon2_sbox sbox_unit1 (
        .x(added1),
        .result(sbox1)
    );

    poseidon2_sbox sbox_unit2 (
        .x(added2),
        .result(sbox2)
    );

    poseidon2_external_linear external_layer (
        .x0(sbox0),
        .x1(sbox1),
        .x2(sbox2),
        .y0(external0),
        .y1(external1),
        .y2(external2)
    );

    poseidon2_internal_linear internal_layer (
        .x0(sbox0),
        .x1(x1),
        .x2(x2),
        .y0(internal0),
        .y1(internal1),
        .y2(internal2)
    );

    assign y0 = is_partial ? internal0 : external0;
    assign y1 = is_partial ? internal1 : external1;
    assign y2 = is_partial ? internal2 : external2;

endmodule
