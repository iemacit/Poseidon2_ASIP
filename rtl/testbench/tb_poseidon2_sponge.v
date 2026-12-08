`timescale 1ns/1ps

module tb_poseidon2_sponge;

    reg clk;
    reg rst_n;
    reg start;

    reg [7:0] msg_length;
    reg [16*254-1:0] message_data;

    wire [253:0] hash_out;
    wire busy;
    wire done;

    reg [255:0] vectors [0:1799];
    reg [253:0] expected_hash;

    integer i;
    integer j;
    integer cycles;
    integer passed;
    integer failed;

    poseidon2_sponge_core #(
        .MAX_MSG_ELEMENTS(16)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .msg_length(msg_length),
        .message_data(message_data),
        .hash_out(hash_out),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        start = 0;
        msg_length = 0;
        message_data = 0;

        passed = 0;
        failed = 0;

        $readmemh(
            "rtl/testbench/poseidon2_sponge_vectors.hex",
            vectors
        );

        repeat (5) @(negedge clk);
        rst_n = 1;

        $display("");
        $display("====================================");
        $display("POSEIDON2 SPONGE RTL RANDOM TEST");
        $display("====================================");

        for (i = 0; i < 100; i = i + 1) begin

            msg_length = vectors[i*18][7:0];
            expected_hash = vectors[i*18+17][253:0];

            message_data = 0;

            for (j = 0; j < 16; j = j + 1) begin
                message_data[j*254 +: 254] =
                    vectors[i*18+1+j][253:0];
            end

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            cycles = 0;

            while (!done && cycles < 500000) begin
                @(negedge clk);
                cycles = cycles + 1;
            end

            if (!done) begin

                $display(
                    "FAIL Test %0d: TIMEOUT",
                    i + 1
                );

                failed = failed + 1;

            end
            else if (hash_out !== expected_hash) begin

                $display("FAIL Test %0d", i + 1);
                $display("Message length: %0d", msg_length);
                $display("Expected: %064h", expected_hash);
                $display("Actual:   %064h", hash_out);

                failed = failed + 1;

            end
            else begin

                $display(
                    "PASS Test %0d / 100 | Length: %0d | Cycles: %0d",
                    i + 1,
                    msg_length,
                    cycles
                );

                passed = passed + 1;

            end

            repeat (2) @(negedge clk);

        end

        $display("");
        $display("====================================");
        $display("POSEIDON2 SPONGE TEST SUMMARY");
        $display("====================================");
        $display("Total tests: 100");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        if (failed == 0)
            $display("SUCCESS: ALL 100 SPONGE TESTS PASSED!");
        else
            $display("ERROR: SOME SPONGE TESTS FAILED!");

        $display("====================================");

        $finish;

    end

    initial begin
        #2000000000;
        $display("GLOBAL TEST TIMEOUT!");
        $finish;
    end

endmodule


