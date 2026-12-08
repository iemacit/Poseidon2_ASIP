`timescale 1ns/1ps

module tb_poseidon2_sbox_montgomery_fast;

    reg clk;
    reg rst_n;
    reg start;
    reg [253:0] x;

    wire [253:0] result;
    wire busy;
    wire done;

    integer test_count;
    integer errors;
    integer cycles;
    integer timeout_count;

    poseidon2_sbox_montgomery_fast uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .x(x),
        .result(result),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    task run_test;
        input [253:0] test_input;
        input [253:0] expected;
        begin
            @(negedge clk);
            x = test_input;
            start = 1;

            @(negedge clk);
            start = 0;

            timeout_count = 0;

            while (done !== 1'b1 && timeout_count < 1000) begin
                @(posedge clk);
                #1;
                timeout_count = timeout_count + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Timeout!");
                errors = errors + 1;
            end
            else if (result !== expected) begin
                $display("ERROR: Input=%h", test_input);
                $display("Expected: %h", expected);
                $display("Actual:   %h", result);
                errors = errors + 1;
            end
            else begin
                $display("Test passed: Input=%h Result=%h",
                         test_input, result);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;
        x = 0;
        errors = 0;
        test_count = 3;

        repeat (3) @(negedge clk);
        rst_n = 1;

        run_test(254'd2, 254'd32);
        run_test(254'd0, 254'd0);
        run_test(254'd1, 254'd1);

        $display("----------------------------------------");
        $display("Fast Montgomery S-Box Test");
        $display("Total tests: %0d", test_count);
        $display("Passed: %0d", test_count-errors);
        $display("Failed: %0d", errors);
        $display("----------------------------------------");

        if (errors == 0)
            $display("All Fast Montgomery S-Box tests passed!");
        else
            $display("Fast Montgomery S-Box tests FAILED!");

        $finish;
    end

endmodule
