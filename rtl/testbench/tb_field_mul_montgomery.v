module tb_field_mul_montgomery;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] a;
    reg [253:0] b;

    wire [253:0] result;
    wire busy;
    wire done;

    integer cycle_count;

    field_mul_montgomery uut (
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
        cycle_count = 0;

        a = 254'h1c14ef83340fbe5eccdd46def0f28c5c6df8ed2b3ec19a53592c68389ffffff6;
        b = 254'h2a1f6744ce179d8e334bea4e696bd28aa4f563c0de22677d05c29c54effffff1;

        #20;
        rst_n = 1;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1'b1);

        $display("Montgomery RTL result:");
        $display("result = %h", result);
        $display("Clock cycles = %0d", cycle_count);

        if (result !== 254'h23da8016bafd9af2ae478ee651564cb821b6df39428b5e68c7a34315efffffe1)
            $fatal(1, "Montgomery multiplication failed!");

        if (cycle_count != 256)
            $fatal(1, "Expected 256 clock cycles!");

        if (busy !== 1'b0)
            $fatal(1, "Busy should be zero!");

        $display("Montgomery multiplication test passed!");
        $display("256 clock cycle test passed!");

        $finish;
    end

    always @(posedge clk) begin
        if (busy)
            cycle_count = cycle_count + 1;
    end

    initial begin
        #10000;
        $fatal(1, "Simulation timeout!");
    end

endmodule
