module tb_poseidon2_internal_linear;

    reg [253:0] x0;
    reg [253:0] x1;
    reg [253:0] x2;

    wire [253:0] y0;
    wire [253:0] y1;
    wire [253:0] y2;

    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    poseidon2_internal_linear uut (
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .y0(y0),
        .y1(y1),
        .y2(y2)
    );

    initial begin
        x0 = 254'd1;
        x1 = 254'd2;
        x2 = 254'd3;
        #10;

        if (y0 !== 254'd7 || y1 !== 254'd8 || y2 !== 254'd12)
            $fatal(1, "Test 1 failed");

        $display("Test 1 passed: [1,2,3] -> [7,8,12]");

        x0 = 254'd0;
        x1 = 254'd0;
        x2 = 254'd0;
        #10;

        if (y0 !== 254'd0 || y1 !== 254'd0 || y2 !== 254'd0)
            $fatal(1, "Test 2 failed");

        $display("Test 2 passed: [0,0,0] -> [0,0,0]");

        x0 = P - 1'b1;
        x1 = 254'd1;
        x2 = 254'd0;
        #10;

        if (y0 !== (P - 254'd1) || y1 !== 254'd1 || y2 !== 254'd0)
            $fatal(1, "Test 3 failed");

        $display("Test 3 passed: modular boundary case");

        $display("All Poseidon2 internal linear layer tests passed!");
        $finish;
    end

endmodule
