module tb_field_mul;

    reg [253:0] a;
    reg [253:0] b;
    wire [253:0] result;

    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    field_mul uut (.a(a), .b(b), .result(result));

    initial begin
        a = 254'd2;
        b = 254'd3;
        #10;
        if (result !== 254'd6) $fatal(1, "Test 1 failed");
        $display("Test 1 passed: 2 * 3 = 6");

        a = 254'd0;
        b = 254'd123;
        #10;
        if (result !== 254'd0) $fatal(1, "Test 2 failed");
        $display("Test 2 passed: 0 * 123 = 0");

        a = P - 1'b1;
        b = 254'd2;
        #10;
        if (result !== (P - 254'd2)) $fatal(1, "Test 3 failed");
        $display("Test 3 passed: (P-1) * 2 = P-2");

        a = P - 1'b1;
        b = P - 1'b1;
        #10;
        if (result !== 254'd1) $fatal(1, "Test 4 failed");
        $display("Test 4 passed: (P-1) * (P-1) = 1");

        $display("All BN254 field multiplication tests passed!");
        $finish;
    end

endmodule
