`timescale 1ns/1ps

module tb_field_mul_montgomery_fast_random;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] a;
    reg [253:0] b;

    wire [253:0] result;
    wire busy;
    wire done;

    reg [255:0] vectors [0:299];

    integer i;
    integer errors;
    integer timeout_count;
    integer total_cycles;

    field_mul_montgomery_fast uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .a(a),
        .b(b),
        .result(result),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;
        a = 0;
        b = 0;
        errors = 0;
        total_cycles = 0;

        $readmemh("rtl/testbench/montgomery_vectors.hex", vectors);

        repeat (3) @(negedge clk);
        rst_n = 1;

        for (i = 0; i < 100; i = i + 1) begin

            @(negedge clk);
            a = vectors[i*3][253:0];
            b = vectors[i*3+1][253:0];
            start = 1;

            @(negedge clk);
            start = 0;

            timeout_count = 0;

            while (done !== 1'b1 && timeout_count < 200) begin
                @(posedge clk);
                #1;
                timeout_count = timeout_count + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Test %0d timed out!", i + 1);
                errors = errors + 1;
            end
            else if (result !== vectors[i*3+2][253:0]) begin
                $display("ERROR: Test %0d failed!", i + 1);
                $display("Expected: %h", vectors[i*3+2][253:0]);
                $display("Actual:   %h", result);
                errors = errors + 1;
            end
            else begin
                $display("Test %0d passed!", i + 1);
            end
        end

        $display("--------------------------------");
        $display("Total tests: 100");
        $display("Passed: %0d", 100-errors);
        $display("Failed: %0d", errors);
        $display("--------------------------------");

        if (errors == 0)
            $display("All 100 FAST Montgomery tests passed!");
        else
            $display("FAST Montgomery tests FAILED!");

        $finish;
    end

    always @(posedge clk) begin
        if (busy)
            total_cycles = total_cycles + 1;
    end

endmodule
