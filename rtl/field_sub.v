module field_sub (
    input  wire [253:0] a,
    input  wire [253:0] b,
    output wire [253:0] result
);

    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    wire [254:0] a_ext;
    wire [254:0] b_ext;
    wire [254:0] p_ext;
    wire [254:0] diff;

    assign a_ext = {1'b0, a};
    assign b_ext = {1'b0, b};
    assign p_ext = {1'b0, P};

    assign diff = (a >= b)
                ? (a_ext - b_ext)
                : (a_ext + p_ext - b_ext);

    assign result = diff[253:0];

endmodule
