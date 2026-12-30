module field_add (
    input  wire [253:0] a,
    input  wire [253:0] b,
    output wire [253:0] result
);

    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    wire [254:0] sum;
    wire [254:0] modulus_extended;

    assign sum = {1'b0, a} + {1'b0, b};
    assign modulus_extended = {1'b0, P};

    // carry bit is zero after reduction
    /* verilator lint_off UNUSEDSIGNAL */
    wire [254:0] reduced;
    /* verilator lint_on UNUSEDSIGNAL */
    assign reduced = sum - modulus_extended;

    assign result = (sum >= modulus_extended)
                  ? reduced[253:0]
                  : sum[253:0];

endmodule
