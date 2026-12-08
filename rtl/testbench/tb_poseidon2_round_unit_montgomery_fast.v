`timescale 1ns/1ps

module tb_poseidon2_round_unit_montgomery_fast;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] x0, x1, x2;
    reg [253:0] rc0, rc1, rc2;
    reg is_partial;

    wire [253:0] y0, y1, y2;
    wire busy, done;

    integer cycles;
    integer passed;
    integer failed;

    poseidon2_round_unit_montgomery_fast uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .x0(x0), .x1(x1), .x2(x2),
        .rc0(rc0), .rc1(rc1), .rc2(rc2),
        .is_partial(is_partial),
        .y0(y0), .y1(y1), .y2(y2),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    task run_test;
        input partial;
        input [253:0] a0, a1, a2;
        input [253:0] c0, c1, c2;
        input [253:0] expected0, expected1, expected2;
        begin
            @(negedge clk);
            x0 = a0; x1 = a1; x2 = a2;
            rc0 = c0; rc1 = c1; rc2 = c2;
            is_partial = partial;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            cycles = 0;
            while (!done && cycles < 2000) begin
                @(negedge clk);
                cycles = cycles + 1;
            end

            if (!done) begin
                $display("FAIL: Timeout");
                failed = failed + 1;
            end
            else if (y0 === expected0 &&
                     y1 === expected1 &&
                     y2 === expected2) begin
                $display("PASS: partial=%0d cycles=%0d", partial, cycles);
                $display("  y0=%h", y0);
                $display("  y1=%h", y1);
                $display("  y2=%h", y2);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: partial=%0d cycles=%0d", partial, cycles);
                $display("  Actual:   %h %h %h", y0, y1, y2);
                $display("  Expected: %h %h %h",
                         expected0, expected1, expected2);
                failed = failed + 1;
            end

            repeat (2) @(negedge clk);
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;

        x0 = 0; x1 = 0; x2 = 0;
        rc0 = 0; rc1 = 0; rc2 = 0;
        is_partial = 0;

        passed = 0;
        failed = 0;

        repeat (4) @(negedge clk);
        rst_n = 1;

        // Test 1: Full Round
        // x = [1,2,3], rc = [0,0,0]
        // S-box = [1,32,243]
        // External matrix = [277,308,519]
        run_test(
            1'b0,
            254'd1, 254'd2, 254'd3,
            254'd0, 254'd0, 254'd0,
            254'd277, 254'd308, 254'd519
        );

        // Test 2: Partial Round
        // S-box(1)=1, internal matrix = [7,8,12]
        run_test(
            1'b1,
            254'd1, 254'd2, 254'd3,
            254'd0, 254'd0, 254'd0,
            254'd7, 254'd8, 254'd12
        );

        // Test 3: Partial Round with nonzero round constant
        // S-box(2)=32, internal matrix = [69,39,43]
        run_test(
            1'b1,
            254'd0, 254'd2, 254'd3,
            254'd2, 254'd0, 254'd0,
            254'd69, 254'd39, 254'd43
        );

        $display("");
        $display("======================================");
        $display("Fast Round Unit Test Results");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("======================================");

        if (failed == 0)
            $display("SUCCESS: All Fast Round Unit tests passed!");
        else
            $display("ERROR: Some tests failed!");

        $finish;
    end

endmodule
