`timescale 1ns/1ps

module tb_poseidon2_iterative_core_montgomery;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] in0, in1, in2;
    wire [253:0] out0, out1, out2;
    wire busy, done;

    integer cycles;
    integer timeout_count;

    poseidon2_iterative_core_montgomery uut (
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

    always @(posedge clk) begin
        if (busy)
            cycles = cycles + 1;
    end

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;
        in0 = 0;
        in1 = 0;
        in2 = 0;
        cycles = 0;
        timeout_count = 0;

        repeat (3) @(negedge clk);
        rst_n = 1;

        @(negedge clk);
        in0 = 254'd0;
        in1 = 254'd1;
        in2 = 254'd2;
        start = 1;

        @(negedge clk);
        start = 0;

        while ((done !== 1'b1) && (timeout_count < 100000)) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        if (done !== 1'b1) begin
            $display("ERROR: Timeout! Core did not finish.");
            $display("Waited cycles: %0d", timeout_count);
            $finish;
        end

        $display("----------------------------------------");
        $display("Poseidon2 Montgomery Core Test");
        $display("----------------------------------------");

        $display("Output 0: %h", out0);
        $display("Output 1: %h", out1);
        $display("Output 2: %h", out2);
        $display("Clock cycles: %0d", cycles);

        if (
            out0 == 254'h0bb61d24daca55eebcb1929a82650f328134334da98ea4f847f760054f4a3033 &&
            out1 == 254'h303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570 &&
            out2 == 254'h1ed25194542b12eef8617361c3ba7c52e660b145994427cc86296242cf766ec8
        ) begin
            $display("SUCCESS: Montgomery Poseidon2 output matches Python reference!");
        end
        else begin
            $display("ERROR: Output does not match Python reference!");
        end

        $display("----------------------------------------");
        $finish;
    end

endmodule
