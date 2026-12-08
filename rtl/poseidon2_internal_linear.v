module poseidon2_internal_linear (
    input  wire [253:0] x0,
    input  wire [253:0] x1,
    input  wire [253:0] x2,
    output wire [253:0] y0,
    output wire [253:0] y1,
    output wire [253:0] y2
);

    wire [253:0] sum01;
    wire [253:0] sum012;
    wire [253:0] x2_twice;

    field_add add1 (
        .a(x0),
        .b(x1),
        .result(sum01)
    );

    field_add add2 (
        .a(sum01),
        .b(x2),
        .result(sum012)
    );

    field_add add3 (
        .a(sum012),
        .b(x0),
        .result(y0)
    );

    field_add add4 (
        .a(sum012),
        .b(x1),
        .result(y1)
    );

    field_add add5 (
        .a(x2),
        .b(x2),
        .result(x2_twice)
    );

    field_add add6 (
        .a(sum012),
        .b(x2_twice),
        .result(y2)
    );

endmodule
