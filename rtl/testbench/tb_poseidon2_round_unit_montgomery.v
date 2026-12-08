`timescale 1ns/1ps

module tb_poseidon2_round_unit_montgomery;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] x0, x1, x2;
    reg [253:0] rc0, rc1, rc2;
    reg is_partial;

    wire [253:0] y0, y1, y2;
    wire busy, done;

    integer errors;
    integer timeout_count;

    poseidon2_round_unit_montgomery uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .rc0(rc0),
        .rc1(rc1),
        .rc2(rc2),
        .is_partial(is_partial),
        .y0(y0),
        .y1(y1),
        .y2(y2),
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

            is_partial = partial;
            x0 = a0;
            x1 = a1;
            x2 = a2;

            rc0 = c0;
            rc1 = c1;
            rc2 = c2;

            start = 1;

            @(negedge clk);
            start = 0;

            timeout_count = 0;

            while (done !== 1'b1 && timeout_count < 1400) begin
                @(posedge clk);
                #1;
                timeout_count = timeout_count + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Round Unit timeout!");
                errors = errors + 1;
            end
            else if (
                y0 !== expected0 ||
                y1 !== expected1 ||
                y2 !== expected2
            ) begin
                $display("ERROR: Round Unit test failed!");
                $display("Expected: %h %h %h",
                         expected0, expected1, expected2);
                $display("Actual:   %h %h %h",
                         y0, y1, y2);
                errors = errors + 1;
            end
            else begin
                if (partial)
                    $display("Partial Round test passed!");
                else
                    $display("Full Round test passed!");
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;

        x0 = 0;
        x1 = 0;
        x2 = 0;

        rc0 = 0;
        rc1 = 0;
        rc2 = 0;

        is_partial = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        rst_n = 1;

        // Test 1: Full Round
        run_test(
            1'b0,
            254'd1, 254'd2, 254'd3,
            254'd0, 254'd0, 254'd0,
            254'd277, 254'd308, 254'd519
        );

        // Test 2: Partial Round
        run_test(
            1'b1,
            254'd1, 254'd2, 254'd3,
            254'd0, 254'd0, 254'd0,
            254'd7, 254'd8, 254'd12
        );

        // Test 3: Partial Round with nonzero constant
        run_test(
            1'b1,
            254'd0, 254'd2, 254'd3,
            254'd2, 254'd0, 254'd0,
            254'd69, 254'd39, 254'd43
        );

        $display("--------------------------------");
        $display("Total tests: 3");
        $display("Failed: %0d", errors);
        $display("--------------------------------");

        if (errors == 0)
            $display("All Montgomery Round Unit tests passed!");
        else
            $display("Montgomery Round Unit tests FAILED!");

        $finish;
    end

endmodule
