module tb_poseidon2_hash_core;

    reg clk;
    reg rst_n;
    reg start;

    reg [253:0] msg0;
    reg [253:0] msg1;

    wire [253:0] hash_out;
    wire busy;
    wire done;

    integer cycles;

    localparam [253:0] EXPECTED_HASH =
        254'h303b6f7c86d043bfcbcc80214f26a30277a15d3f74ca654992defe7ff8d03570;

    poseidon2_hash_core uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),

        .msg0(msg0),
        .msg1(msg1),

        .hash_out(hash_out),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        start = 0;

        msg0 = 254'd1;
        msg1 = 254'd2;

        cycles = 0;

        repeat (5) @(negedge clk);
        rst_n = 1;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        while (!done && cycles < 50000) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        $display("");
        $display("====================================");
        $display("POSEIDON2 HASH CORE TEST");
        $display("====================================");

        if (!done) begin
            $display("FAIL: Hash operation timeout!");
            $display("Cycles: %0d", cycles);
            $finish;
        end

        $display("Message 0: %h", msg0);
        $display("Message 1: %h", msg1);
        $display("Hash output: %h", hash_out);
        $display("Expected:    %h", EXPECTED_HASH);
        $display("Clock cycles: %0d", cycles);

        if (hash_out === EXPECTED_HASH) begin
            $display("SUCCESS: Poseidon2 Hash test passed!");
        end
        else begin
            $display("FAIL: Hash output does not match!");
        end

        $display("====================================");
        $finish;
    end

endmodule
