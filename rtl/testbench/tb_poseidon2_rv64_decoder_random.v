
`timescale 1ns/1ps

module tb_poseidon2_rv64_decoder_random;

    reg clk;
    reg rst_n;

    reg instr_valid;
    reg [31:0] instruction;
    reg [63:0] rs1_data;
    reg [63:0] rs2_data;

    wire instr_ready;
    wire [63:0] rd_data;
    wire rd_valid;
    wire [4:0] rd_address;
    wire busy;
    wire done;
    wire illegal_instruction;

    localparam P2LOAD  = 3'b000;
    localparam P2CFG   = 3'b001;
    localparam P2START = 3'b010;
    localparam P2WAIT  = 3'b011;
    localparam P2READ  = 3'b100;

    reg [255:0] vectors [0:1799];

    reg [255:0] message_word;
    reg [253:0] expected_hash;
    reg [253:0] actual_hash;

    reg [63:0] result0;
    reg [63:0] result1;
    reg [63:0] result2;
    reg [63:0] result3;

    reg [7:0] msg_length;
    reg [7:0] element_index;
    reg [1:0] chunk_index;

    integer i;
    integer j;
    integer k;
    integer cycles;
    integer passed;
    integer failed;
    integer local_wait;

    poseidon2_rv64_decoder uut (
        .clk(clk),
        .rst_n(rst_n),
        .instr_valid(instr_valid),
        .instruction(instruction),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .instr_ready(instr_ready),
        .rd_data(rd_data),
        .rd_valid(rd_valid),
        .rd_address(rd_address),
        .busy(busy),
        .done(done),
        .illegal_instruction(illegal_instruction)
    );

    always #5 clk = ~clk;

    task send_instruction;
        input [2:0] funct3;
        input [4:0] rd;
        input [63:0] data1;
        input [63:0] data2;
        integer timeout;
        begin
            @(negedge clk);

            instruction = {
                7'b0000000,
                5'd0,
                5'd1,
                funct3,
                rd,
                7'h0B
            };

            rs1_data = data1;
            rs2_data = data2;
            instr_valid = 1'b1;

            timeout = 0;
            #1;

            while ((instr_ready !== 1'b1) &&
                   (timeout < 100)) begin
                @(negedge clk);
                timeout = timeout + 1;
            end

            if (instr_ready !== 1'b1) begin
                $display("ERROR: Instruction timeout!");
                $display("Command = %b", funct3);
                $fatal(1);
            end

            @(posedge clk);
            #1;
            instr_valid = 1'b0;
        end
    endtask

    task wait_for_sponge;
        integer timeout;
        begin
            timeout = 0;

            while ((done !== 1'b1) &&
                   (timeout < 500000)) begin
                @(negedge clk);
                timeout = timeout + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Sponge timeout!");
                $fatal(1);
            end

            cycles = timeout;
        end
    endtask

    initial begin

        clk = 0;
        rst_n = 0;

        instr_valid = 0;
        instruction = 0;
        rs1_data = 0;
        rs2_data = 0;

        passed = 0;
        failed = 0;
        cycles = 0;

        message_word = 0;
        expected_hash = 0;
        actual_hash = 0;

        result0 = 0;
        result1 = 0;
        result2 = 0;
        result3 = 0;

        msg_length = 0;
        element_index = 0;
        chunk_index = 0;

        $readmemh(
            "rtl/testbench/poseidon2_sponge_vectors.hex",
            vectors
        );

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        $display("");
        $display("======================================");
        $display("RV64 DECODER - 100 SPONGE TESTS");
        $display("======================================");

        for (i = 0; i < 100; i = i + 1) begin

            msg_length = vectors[i*18][7:0];
            expected_hash = vectors[i*18+17][253:0];

            // P2LOAD: Mesaj elemanlarini yukle

            for (j = 0; j < msg_length; j = j + 1) begin

                message_word = vectors[i*18+1+j];

                element_index = j;

                for (k = 0; k < 4; k = k + 1) begin

                    chunk_index = k;

                    send_instruction(
                        P2LOAD,
                        5'd0,
                        message_word[k*64 +: 64],
                        {54'd0, chunk_index, element_index}
                    );

                    if (illegal_instruction !== 1'b0) begin
                        $display(
                            "FAIL Test %0d: P2LOAD",
                            i + 1
                        );
                        $fatal(1);
                    end

                end
            end

            // P2CFG: Mesaj uzunlugu

            send_instruction(
                P2CFG,
                5'd0,
                {56'd0, msg_length},
                64'd0
            );

            if (illegal_instruction !== 1'b0) begin
                $display("FAIL Test %0d: P2CFG", i + 1);
                $fatal(1);
            end

            // P2START

            send_instruction(
                P2START,
                5'd0,
                64'd0,
                64'd0
            );

            if (illegal_instruction !== 1'b0) begin
                $display("FAIL Test %0d: P2START", i + 1);
                $fatal(1);
            end

            // Hesaplama tamamlanmasini bekle

            wait_for_sponge();

            // P2WAIT

            send_instruction(
                P2WAIT,
                5'd0,
                64'd0,
                64'd0
            );

            if (illegal_instruction !== 1'b0) begin
                $display("FAIL Test %0d: P2WAIT", i + 1);
                $fatal(1);
            end

            // P2READ: Dört parçayı oku

            send_instruction(P2READ, 5'd5, 64'd0, 64'd0);
            if (rd_valid !== 1'b1 || rd_address !== 5'd5)
                $fatal(1, "P2READ chunk 0 failed");
            result0 = rd_data;

            send_instruction(P2READ, 5'd6, 64'd1, 64'd0);
            if (rd_valid !== 1'b1 || rd_address !== 5'd6)
                $fatal(1, "P2READ chunk 1 failed");
            result1 = rd_data;

            send_instruction(P2READ, 5'd7, 64'd2, 64'd0);
            if (rd_valid !== 1'b1 || rd_address !== 5'd7)
                $fatal(1, "P2READ chunk 2 failed");
            result2 = rd_data;

            send_instruction(P2READ, 5'd8, 64'd3, 64'd0);
            if (rd_valid !== 1'b1 || rd_address !== 5'd8)
                $fatal(1, "P2READ chunk 3 failed");
            result3 = rd_data;

            actual_hash = {
                result3[61:0],
                result2,
                result1,
                result0
            };

            // Python referansi ile karsilastir

            if (actual_hash === expected_hash) begin

                passed = passed + 1;

                $display(
                    "PASS Test %0d / 100 | Length: %0d | Cycles: %0d",
                    i + 1,
                    msg_length,
                    cycles
                );

            end
            else begin

                failed = failed + 1;

                $display("FAIL Test %0d", i + 1);
                $display("Expected: %064h", expected_hash);
                $display("Actual:   %064h", actual_hash);

                $fatal(1);
            end

        end

        $display("");
        $display("======================================");
        $display("RV64 DECODER RANDOM TEST SUMMARY");
        $display("======================================");

        $display("Total tests : 100");
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);

        if (passed == 100 && failed == 0)
            $display("SUCCESS: ALL 100 DECODER TESTS PASSED!");
        else
            $display("ERROR: SOME TESTS FAILED!");

        $display("======================================");

        $finish;

    end

    initial begin
        #(64'd20000000000);
        $display("ERROR: GLOBAL SIMULATION TIMEOUT!");
        $fatal(1);
    end

endmodule
