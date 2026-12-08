module tb_poseidon2_partial_round;

    reg [253:0] x0, x1, x2;
    reg [253:0] rc0;

    wire [253:0] y0, y1, y2;

    poseidon2_partial_round uut (
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .rc0(rc0),
        .y0(y0),
        .y1(y1),
        .y2(y2)
    );

    initial begin
        rc0 = 254'd0;

        x0 = 254'd1;
        x1 = 254'd2;
        x2 = 254'd3;
        #10;

        if (y0 !== 254'd7 ||
            y1 !== 254'd8 ||
            y2 !== 254'd12)
            $fatal(1, "Test 1 failed");

        $display("Test 1 passed: zero constant Partial Round");

        rc0 = 254'd2;

        x0 = 254'd0;
        x1 = 254'd2;
        x2 = 254'd3;
        #10;

        if (y0 !== 254'd69 ||
            y1 !== 254'd39 ||
            y2 !== 254'd43)
            $fatal(1, "Test 2 failed");

        $display("Test 2 passed: nonzero constant Partial Round");

        rc0 = 254'd0;
        x0 = 254'd0;
        x1 = 254'd0;
        x2 = 254'd0;
        #10;

        if (y0 !== 254'd0 ||
            y1 !== 254'd0 ||
            y2 !== 254'd0)
            $fatal(1, "Test 3 failed");

        $display("Test 3 passed: zero state");

        $display("All Poseidon2 Partial Round tests passed!");
        $finish;
    end

endmodule
