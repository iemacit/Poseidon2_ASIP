
`timescale 1ns/1ps

module tb_poseidon2_rv64_compiler_codes;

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

    integer test_count;
    integer wait_count;
    integer j;

    reg [63:0] result0;
    reg [63:0] result1;
    reg [63:0] result2;
    reg [63:0] result3;
    reg [253:0] actual;

    localparam [253:0] EXPECTED_HASH =
        254'h19a4b62a3ec1c18d26e06c4ccb89cfd4cc36424b4c76f51cc7af393b41acca4e;

    localparam P2LOAD  = 3'b000;
    localparam P2CFG   = 3'b001;
    localparam P2START = 3'b010;
    localparam P2WAIT  = 3'b011;
    localparam P2READ  = 3'b100;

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

    // R-type komut gönderme
    task send_instruction;
        input [2:0] funct3;
        input [4:0] rd;
        input [63:0] data1;
        input [63:0] data2;
        integer local_wait;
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

            local_wait = 0;
            #1;

            while ((instr_ready !== 1'b1) &&
                   (local_wait < 100)) begin
                @(negedge clk);
                local_wait = local_wait + 1;
            end

            if (instr_ready !== 1'b1) begin
                $display("ERROR: Instruction ready timeout!");
                $display("funct3 = %b", funct3);
                $display("busy = %b", busy);
                $display("done = %b", done);
                $fatal(1);
            end

            @(posedge clk);
            #1;
            instr_valid = 1'b0;
        end
    endtask


    // Derleyicinin ürettiği gerçek 32-bit komutu decoder'a uygula.
    task send_compiler_instruction;
        input [31:0] machine_instruction;
        input [63:0] data1;
        input [63:0] data2;
        integer local_wait;
        begin
            @(negedge clk);
            instruction = machine_instruction;
            rs1_data = data1;
            rs2_data = data2;
            instr_valid = 1'b1;

            local_wait = 0;
            #1;

            while ((instr_ready !== 1'b1) &&
                   (local_wait < 100)) begin
                @(negedge clk);
                local_wait = local_wait + 1;
            end

            if (instr_ready !== 1'b1) begin
                $display("ERROR: Compiler instruction ready timeout!");
                $display("Instruction = %08h", machine_instruction);
                $fatal(1);
            end

            @(posedge clk);
            #1;
            instr_valid = 1'b0;
        end
    endtask

    // Sponge tamamlanmasını sınırlı süre bekle
    task wait_for_sponge;
        integer local_wait;
        begin
            local_wait = 0;

            while ((done !== 1'b1) &&
                   (local_wait < 500000)) begin
                @(negedge clk);
                local_wait = local_wait + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Sponge completion timeout!");
                $display("busy = %b", busy);
                $display("done = %b", done);
                $fatal(1);
            end
        end
    endtask

    initial begin
        clk = 0;
        rst_n = 0;

        instr_valid = 0;
        instruction = 0;
        rs1_data = 0;
        rs2_data = 0;

        test_count = 0;

        result0 = 0;
        result1 = 0;
        result2 = 0;
        result3 = 0;
        actual = 0;

        $display("======================================");
        $display("POSEIDON2 RV64 DECODER FULL TEST");
        $display("======================================");

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // TEST 1-4: Mesaj elemanı 0 = 1
        // Dört adet 64-bit chunk yükleniyor.
        for (j = 0; j < 4; j = j + 1) begin
            send_compiler_instruction(
                32'h0106800B,
                (j == 0) ? 64'd1 : 64'd0,
                {54'd0, j[1:0], 8'd0}
            );

            if (illegal_instruction !== 1'b0)
                $fatal(1, "FAIL: P2LOAD element 0");

            test_count = test_count + 1;
        end

        $display("PASS: P2LOAD element 0 (4 chunks)");

        // TEST 5-8: Mesaj elemanı 1 = 2
        for (j = 0; j < 4; j = j + 1) begin
            send_compiler_instruction(
                32'h0106800B,
                (j == 0) ? 64'd2 : 64'd0,
                {54'd0, j[1:0], 8'd1}
            );

            if (illegal_instruction !== 1'b0)
                $fatal(1, "FAIL: P2LOAD element 1");

            test_count = test_count + 1;
        end

        $display("PASS: P2LOAD element 1 (4 chunks)");

        // TEST 9: Mesaj uzunluğu = 2
        send_compiler_instruction(32'h0005900B, 64'd2, 64'd0);

        if (illegal_instruction !== 1'b0)
            $fatal(1, "FAIL: P2CFG");

        test_count = test_count + 1;
        $display("PASS: P2CFG");
	$display("--------------------------------------");
$display("DEBUG: LOADED MESSAGE");
$display("Message element 0 = %064h",
    uut.accelerator.message_reg[253:0]);

$display("Message element 1 = %064h",
    uut.accelerator.message_reg[507:254]);

$display("--------------------------------------");	
        // TEST 10: Geçersiz komut algılama
        send_instruction(3'b101, 5'd0, 64'd0, 64'd0);

        if (illegal_instruction !== 1'b1)
            $fatal(1, "FAIL: Illegal instruction detection");

        test_count = test_count + 1;
        $display("PASS: Illegal instruction detection");

        // TEST 11: P2START
        send_compiler_instruction(32'h0000200B, 64'd0, 64'd0);

        if (illegal_instruction !== 1'b0)
            $fatal(1, "FAIL: P2START");

        test_count = test_count + 1;
        $display("PASS: P2START accepted");
        $display("Poseidon2 Sponge calculation started...");

        // İşlem tamamlanana kadar bekle
        wait_for_sponge();

        $display("PASS: Sponge calculation completed");
	$display("DEBUG: INTERNAL SPONGE HASH");
$display("Internal hash = %064h",
    uut.accelerator.hash_result);

        // TEST 12: P2WAIT
        send_compiler_instruction(32'h0000300B, 64'd0, 64'd0);

        if (illegal_instruction !== 1'b0)
            $fatal(1, "FAIL: P2WAIT");

        test_count = test_count + 1;
        $display("PASS: P2WAIT");

        // TEST 13-16: P2READ
        send_compiler_instruction(32'h0007C70B, 64'd0, 64'd0);

        if (rd_valid !== 1'b1)
            $fatal(1, "FAIL: P2READ chunk 0");

        result0 = rd_data;
        if (rd_address !== 5'd14)
            $fatal(1, "FAIL: P2READ rd address 0");

        test_count = test_count + 1;
        $display("PASS: P2READ chunk 0");

        send_compiler_instruction(32'h0007C70B, 64'd1, 64'd0);

        if (rd_valid !== 1'b1)
            $fatal(1, "FAIL: P2READ chunk 1");

        result1 = rd_data;
        if (rd_address !== 5'd14)
            $fatal(1, "FAIL: P2READ rd address 1");

        test_count = test_count + 1;
        $display("PASS: P2READ chunk 1");

        send_compiler_instruction(32'h0007C70B, 64'd2, 64'd0);

        if (rd_valid !== 1'b1)
            $fatal(1, "FAIL: P2READ chunk 2");

        result2 = rd_data;
        if (rd_address !== 5'd14)
            $fatal(1, "FAIL: P2READ rd address 2");

        test_count = test_count + 1;
        $display("PASS: P2READ chunk 2");

        send_compiler_instruction(32'h0007C70B, 64'd3, 64'd0);

        if (rd_valid !== 1'b1)
            $fatal(1, "FAIL: P2READ chunk 3");

        result3 = rd_data;
        if (rd_address !== 5'd14)
            $fatal(1, "FAIL: P2READ rd address 3");

        test_count = test_count + 1;
        $display("PASS: P2READ chunk 3");

        // Dört parçayı 254-bit sonuçta birleştir
        actual = {
            result3[61:0],
            result2,
            result1,
            result0
        };

        $display("--------------------------------------");
        $display("Expected: %064h", EXPECTED_HASH);
        $display("Actual:   %064h", actual);
        $display("--------------------------------------");

        if (actual !== EXPECTED_HASH) begin
            $display("ERROR: HASH RESULT MISMATCH!");
            $fatal(1);
        end

        $display("SUCCESS: HASH OUTPUT MATCHES PYTHON!");
        $display("--------------------------------------");
        $display("Total tests: %0d", test_count);
        $display("Passed: %0d", test_count);
        $display("Failed: 0");
        $display("SUCCESS: RV64 DECODER FULL TEST PASSED!");
        $display("--------------------------------------");

        $finish;
    end

    // Genel zaman aşımı
    initial begin
        #2000000000;
        $display("ERROR: GLOBAL SIMULATION TIMEOUT!");
        $fatal(1);
    end

endmodule
