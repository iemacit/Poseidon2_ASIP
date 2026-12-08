module tb_poseidon2_full_round;

    reg [253:0] x0, x1, x2;
    reg [253:0] rc0, rc1, rc2;

    wire [253:0] y0, y1, y2;

    poseidon2_full_round uut (
        .x0(x0), .x1(x1), .x2(x2),
        .rc0(rc0), .rc1(rc1), .rc2(rc2),
        .y0(y0), .y1(y1), .y2(y2)
    );

    initial begin
        rc0 = 254'd0;
        rc1 = 254'd0;
        rc2 = 254'd0;

        x0 = 254'd1;
        x1 = 254'd2;
        x2 = 254'd3;
        #10;

        if (y0 !== 254'd277 ||
            y1 !== 254'd308 ||
            y2 !== 254'd519)
            $fatal(1, "Test 1 failed");

        $display("Test 1 passed: zero constants Full Round");

        x0 = 254'd0;
        x1 = 254'd0;
        x2 = 254'd0;
        #10;

        if (y0 !== 254'd0 ||
            y1 !== 254'd0 ||
            y2 !== 254'd0)
            $fatal(1, "Test 2 failed");

        $display("Test 2 passed: zero state and zero constants");

        $display("All Poseidon2 Full Round tests passed!");
        $finish;
    end

endmodule
