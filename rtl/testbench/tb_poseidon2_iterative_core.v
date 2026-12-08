module tb_poseidon2_iterative_core;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] in0, in1, in2;

    wire [253:0] out0, out1, out2;
    wire busy, done;

    integer cycle_count;

    poseidon2_iterative_core uut (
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

        in0 = 254'd0;
        in1 = 254'd0;
        in2 = 254'd0;

        cycle_count = 0;

        #20;
        rst_n = 1;

        @(negedge clk);

        in0 = 254'd0;
        in1 = 254'd1;
        in2 = 254'd2;
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1'b1);

        $display("Iterative Core output:");
        $display("out0 = %h", out0);
        $display("out1 = %h", out1);
        $display("out2 = %h", out2);

        if (out0 !== 254'h0bb61d24daca55eebcb1929a82650f328134334da98ea4f847f760054f4a3033)
            $fatal(1, "Output 0 mismatch!");

        if (out1 !== 254'h303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570)
            $fatal(1, "Output 1 mismatch!");

        if (out2 !== 254'h1ed25194542b12eef8617361c3ba7c52e660b145994427cc86296242cf766ec8)
            $fatal(1, "Output 2 mismatch!");

        if (busy !== 1'b0)
            $fatal(1, "Busy signal should be zero after completion!");

        $display("Completed clock cycles: %0d", cycle_count);
        if (cycle_count != 64) $fatal(1, "Expected 64 cycles!");
        $display("64 clock cycle test passed!");
        $display("Reference vector test passed!");
        $display("All Poseidon2 Iterative Core tests passed!");

        $finish;
    end

    always @(posedge clk) begin
        if (busy)
            cycle_count = cycle_count + 1;
    end

    initial begin
        #100000;
        $fatal(1, "Simulation timeout!");
    end

endmodule

