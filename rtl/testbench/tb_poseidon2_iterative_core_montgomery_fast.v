`timescale 1ns/1ps

module tb_poseidon2_iterative_core_montgomery_fast;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] in0;
    reg [253:0] in1;
    reg [253:0] in2;

    wire [253:0] out0;
    wire [253:0] out1;
    wire [253:0] out2;

    wire busy;
    wire done;

    integer cycles;

    localparam [253:0] EXPECTED0 =
        254'h0bb61d24daca55eebcb1929a82650f328134334da98ea4f847f760054f4a3033;

    localparam [253:0] EXPECTED1 =
        254'h303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570;

    localparam [253:0] EXPECTED2 =
        254'h1ed25194542b12eef8617361c3ba7c52e660b145994427cc86296242cf766ec8;

    poseidon2_iterative_core_montgomery_fast uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .in0(in0),
        .in1(in1),
        .in2(in2),

        .out0(out0),
        .out1(out1),
        .out2(out2),

        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        start = 0;

        in0 = 0;
        in1 = 0;
        in2 = 0;

        cycles = 0;

        repeat (5) @(negedge clk);
        rst_n = 1;

        repeat (2) @(negedge clk);

        in0 = 254'd0;
        in1 = 254'd1;
        in2 = 254'd2;

        start = 1;

        @(negedge clk);
        start = 0;

        while (!done && cycles < 60000) begin
            @(negedge clk);
            cycles = cycles + 1;

            if ((cycles % 5000) == 0)
                $display("Progress: %0d cycles", cycles);
        end

        $display("");
        $display("==========================================");
        $display("FAST POSEIDON2 CORE TEST");
        $display("==========================================");

        if (!done) begin
            $display("ERROR: Timeout!");
            $display("Cycles: %0d", cycles);
        end
        else begin
            $display("Input: [0, 1, 2]");
            $display("");
            $display("Output 0: %h", out0);
            $display("Output 1: %h", out1);
            $display("Output 2: %h", out2);
            $display("");
            $display("Clock cycles: %0d", cycles);

            if (out0 === EXPECTED0 &&
                out1 === EXPECTED1 &&
                out2 === EXPECTED2) begin

                $display("");
                $display("SUCCESS: Fast Montgomery Poseidon2 output");
                $display("matches Python reference!");
            end
            else begin
                $display("");
                $display("ERROR: Output does NOT match Python reference!");
                $display("Expected 0: %h", EXPECTED0);
                $display("Expected 1: %h", EXPECTED1);
                $display("Expected 2: %h", EXPECTED2);
            end
        end

        $display("==========================================");

        $finish;
    end

endmodule
