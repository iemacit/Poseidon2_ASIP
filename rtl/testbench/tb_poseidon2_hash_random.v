`timescale 1ns/1ps

module tb_poseidon2_hash_random;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] msg0;
    reg [253:0] msg1;

    wire [253:0] hash_out;
    wire busy;
    wire done;

    reg [255:0] vectors [0:299];

    reg [255:0] expected_hash;

    integer i;
    integer cycles;
    integer passed;
    integer failed;

    poseidon2_hash_core uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .msg0(msg0),
        .msg1(msg1),
        .hash_out(hash_out),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        start = 0;

        msg0 = 0;
        msg1 = 0;

        passed = 0;
        failed = 0;

        $readmemh(
            "rtl/testbench/poseidon2_hash_random_vectors.hex",
            vectors
        );

        repeat (5) @(negedge clk);
        rst_n = 1;

        $display("");
        $display("====================================");
        $display("POSEIDON2 HASH RANDOM TEST");
        $display("====================================");

        for (i = 0; i < 100; i = i + 1) begin

            msg0 = vectors[i*3][253:0];
            msg1 = vectors[i*3+1][253:0];
            expected_hash = vectors[i*3+2];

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
                    "FAIL Test %0d: TIMEOUT after %0d cycles",
                    i + 1,
                    cycles
                );
                failed = failed + 1;
            end
            else if (hash_out !== expected_hash[253:0]) begin
                $display("FAIL Test %0d", i + 1);
                $display("Message 0: %064h", msg0);
                $display("Message 1: %064h", msg1);
                $display("Expected:  %064h", expected_hash[253:0]);
                $display("Actual:    %064h", hash_out);

                failed = failed + 1;
            end
            else begin
                $display(
                    "PASS Test %0d / 100 - %0d cycles",
                    i + 1,
                    cycles
                );

                passed = passed + 1;
            end

            repeat (2) @(negedge clk);

        end

        $display("");
        $display("====================================");
        $display("POSEIDON2 HASH RANDOM TEST SUMMARY");
        $display("====================================");
        $display("Total tests: 100");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        if (failed == 0)
            $display("SUCCESS: ALL 100 HASH TESTS PASSED!");
        else
            $display("ERROR: SOME HASH TESTS FAILED!");

        $display("====================================");

        $finish;

    end

    initial begin
        #600000000;
        $display("GLOBAL TEST TIMEOUT!");
        $finish;
    end

endmodule
