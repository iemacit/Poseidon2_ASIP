`timescale 1ns/1ps

module tb_poseidon2_random;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] in0, in1, in2;

    wire [253:0] out0, out1, out2;
    wire busy, done;

    reg [255:0] vectors [0:599];

    integer test_index;
    integer cycles;
    integer passed;
    integer failed;

    reg [253:0] expected0;
    reg [253:0] expected1;
    reg [253:0] expected2;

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

        passed = 0;
        failed = 0;

        $readmemh(
            "rtl/testbench/poseidon2_random_vectors.hex",
            vectors
        );

        repeat (5) @(negedge clk);
        rst_n = 1;

        repeat (2) @(negedge clk);

        for (test_index = 0; test_index < 100;
             test_index = test_index + 1) begin

            in0 = vectors[test_index * 6 + 0][253:0];
            in1 = vectors[test_index * 6 + 1][253:0];
            in2 = vectors[test_index * 6 + 2][253:0];

            expected0 = vectors[test_index * 6 + 3][253:0];
            expected1 = vectors[test_index * 6 + 4][253:0];
            expected2 = vectors[test_index * 6 + 5][253:0];

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            cycles = 0;

            while (!done && cycles < 50000) begin
                @(negedge clk);
                cycles = cycles + 1;
            end

            if (!done) begin
                $display(
                    "FAIL Test %0d: TIMEOUT",
                    test_index + 1
                );
                failed = failed + 1;
            end
            else if (
                out0 === expected0 &&
                out1 === expected1 &&
                out2 === expected2
            ) begin
                $display(
                    "PASS Test %0d / 100 - %0d cycles",
                    test_index + 1,
                    cycles
                );
                passed = passed + 1;
            end
            else begin
                $display(
                    "FAIL Test %0d: OUTPUT MISMATCH",
                    test_index + 1
                );

                $display("Input 0: %h", in0);
                $display("Input 1: %h", in1);
                $display("Input 2: %h", in2);

                $display("Actual 0:   %h", out0);
                $display("Expected 0: %h", expected0);

                $display("Actual 1:   %h", out1);
                $display("Expected 1: %h", expected1);

                $display("Actual 2:   %h", out2);
                $display("Expected 2: %h", expected2);

                failed = failed + 1;
            end

            repeat (2) @(negedge clk);

        end

        $display("");
        $display("====================================");
        $display("POSEIDON2 RANDOM TEST SUMMARY");
        $display("====================================");

        $display("Total tests: 100");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        if (failed == 0)
            $display("SUCCESS: ALL 100 TESTS PASSED!");
        else
            $display("ERROR: SOME TESTS FAILED!");

        $display("====================================");

        $finish;

    end

endmodule
