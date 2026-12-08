module tb_poseidon2_permutation;

    reg [253:0] in0;
    reg [253:0] in1;
    reg [253:0] in2;

    wire [253:0] out0;
    wire [253:0] out1;
    wire [253:0] out2;

    localparam [253:0] EXPECTED0 =
        254'h0bb61d24daca55eebcb1929a82650f328134334da98ea4f847f760054f4a3033;

    localparam [253:0] EXPECTED1 =
        254'h303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570;

    localparam [253:0] EXPECTED2 =
        254'h1ed25194542b12eef8617361c3ba7c52e660b145994427cc86296242cf766ec8;

    poseidon2_permutation uut (
        .in0(in0),
        .in1(in1),
        .in2(in2),
        .out0(out0),
        .out1(out1),
        .out2(out2)
    );

    initial begin
        in0 = 254'd0;
        in1 = 254'd1;
        in2 = 254'd2;

        #100;

        $display("Poseidon2 RTL output:");
        $display("out0 = %h", out0);
        $display("out1 = %h", out1);
        $display("out2 = %h", out2);

        if (out0 !== EXPECTED0 ||
            out1 !== EXPECTED1 ||
            out2 !== EXPECTED2)
            $fatal(1, "Poseidon2 reference vector mismatch!");

        $display("Reference vector test passed!");
        $display("Full Poseidon2 permutation test passed!");

        $finish;
    end

endmodule
