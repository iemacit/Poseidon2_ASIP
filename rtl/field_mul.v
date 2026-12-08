module field_mul (
    input  wire [253:0] a,
    input  wire [253:0] b,
    output wire [253:0] result
);

    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    wire [507:0] product;
    wire [507:0] remainder;

    assign product = a * b;
    assign remainder = product % P;
    assign result = remainder[253:0];

endmodule
