module tb_poseidon2_sbox;

    reg [253:0] x;
    wire [253:0] result;

    poseidon2_sbox uut (
        .x(x),
        .result(result)
    );

    initial begin
        x = 254'd2;
        #10;
        if (result !== 254'd32) $fatal(1, "Test 1 failed");
        $display("Test 1 passed: 2^5 = 32");

        x = 254'd0;
        #10;
        if (result !== 254'd0) $fatal(1, "Test 2 failed");
        $display("Test 2 passed: 0^5 = 0");

        x = 254'd1;
        #10;
        if (result !== 254'd1) $fatal(1, "Test 3 failed");
        $display("Test 3 passed: 1^5 = 1");

        $display("All Poseidon2 S-Box tests passed!");
        $finish;
    end

endmodule
