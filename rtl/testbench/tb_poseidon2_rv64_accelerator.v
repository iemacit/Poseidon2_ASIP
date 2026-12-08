
`timescale 1ns/1ps

module tb_poseidon2_rv64_accelerator;

    reg clk;
    reg rst_n;

    reg cmd_valid;
    reg [2:0] cmd;
    reg [63:0] rs1_data;
    reg [63:0] rs2_data;

    wire cmd_ready;
    wire [63:0] rd_data;
    wire rd_valid;
    wire busy;
    wire done;
    wire cmd_error;

    reg [255:0] vectors [0:1799];
    reg [255:0] expected;

    reg [63:0] result0;
    reg [63:0] result1;
    reg [63:0] result2;
    reg [63:0] result3;

    reg [253:0] actual;

    integer i;
    integer j;

    localparam P2LOAD  = 3'b000;
    localparam P2CFG   = 3'b001;
    localparam P2START = 3'b010;
    localparam P2WAIT  = 3'b011;
    localparam P2READ  = 3'b100;

    poseidon2_rv64_accelerator #(
        .MAX_MSG_ELEMENTS(16)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .cmd_valid(cmd_valid),
        .cmd(cmd),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .cmd_ready(cmd_ready),
        .rd_data(rd_data),
        .rd_valid(rd_valid),
        .busy(busy),
        .done(done),
        .cmd_error(cmd_error)
    );

    always #5 clk = ~clk;

    task issue_command;
        input [2:0] command_code;
        input [63:0] data1;
        input [63:0] data2;

        begin
            @(negedge clk);

            while (!cmd_ready)
                @(negedge clk);

            cmd = command_code;
            rs1_data = data1;
            rs2_data = data2;
            cmd_valid = 1'b1;

            @(posedge clk);
            #1;

            cmd_valid = 1'b0;
        end
    endtask

    initial begin

        clk = 0;
        rst_n = 0;

        cmd_valid = 0;
        cmd = 0;
        rs1_data = 0;
        rs2_data = 0;

        result0 = 0;
        result1 = 0;
        result2 = 0;
        result3 = 0;

        $readmemh(
            "rtl/testbench/poseidon2_sponge_vectors.hex",
            vectors
        );

        // Test 3: Message [1,2]
        expected = vectors[3*18+17];

        $display("====================================");
        $display("RV64 POSEIDON2 ACCELERATOR TEST");
        $display("====================================");

        #20;
        rst_n = 1;

        // Load message element 0 = 1
        for (j = 0; j < 4; j = j + 1) begin
            issue_command(
                P2LOAD,
                (j == 0) ? 64'd1 : 64'd0,
                {54'd0, j[1:0], 8'd0}
            );
        end

        // Load message element 1 = 2
        for (j = 0; j < 4; j = j + 1) begin
            issue_command(
                P2LOAD,
                (j == 0) ? 64'd2 : 64'd0,
                {54'd0, j[1:0], 8'd1}
            );
        end

        $display("PASS: P2LOAD commands accepted");

        // Configure message length = 2
        issue_command(P2CFG, 64'd2, 64'd0);

        $display("PASS: P2CFG command accepted");

        // Start Poseidon2 Sponge
        issue_command(P2START, 64'd0, 64'd0);

        $display("Poseidon2 calculation started...");

        // Wait for completion
        wait(done == 1'b1);

        $display("PASS: Poseidon2 calculation completed");

        // P2WAIT
        issue_command(P2WAIT, 64'd0, 64'd0);

        // Read output chunk 0
        issue_command(P2READ, 64'd0, 64'd0);
        if (rd_valid)
            result0 = rd_data;
        else
            $fatal(1, "P2READ chunk 0 failed");

        // Read output chunk 1
        issue_command(P2READ, 64'd1, 64'd0);
        if (rd_valid)
            result1 = rd_data;
        else
            $fatal(1, "P2READ chunk 1 failed");

        // Read output chunk 2
        issue_command(P2READ, 64'd2, 64'd0);
        if (rd_valid)
            result2 = rd_data;
        else
            $fatal(1, "P2READ chunk 2 failed");

        // Read output chunk 3
        issue_command(P2READ, 64'd3, 64'd0);
        if (rd_valid)
            result3 = rd_data;
        else
            $fatal(1, "P2READ chunk 3 failed");

        actual = {
            result3[61:0],
            result2,
            result1,
            result0
        };

        $display("------------------------------------");
        $display("Expected: %064h", expected);
        $display("Actual:   %064h", actual);
        $display("------------------------------------");

        if (actual === expected[253:0]) begin
            $display("SUCCESS: RV64 ACCELERATOR TEST PASSED!");
        end else begin
            $display("ERROR: HASH RESULT MISMATCH!");
            $fatal(1);
        end

        if (cmd_error) begin
            $display("ERROR: Invalid command detected");
            $fatal(1);
        end

        $display("All RV64 interface checks passed!");

        $finish;
    end

    initial begin
        #2000000000;
        $display("ERROR: GLOBAL TIMEOUT!");
        $finish;
    end

endmodule
