`timescale 1ns/1ps

module tb_poseidon2_rv64_assembler;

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

    reg [31:0] machine_code [0:4];

    integer i;
    integer wait_count;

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

    task send_command;
        input [31:0] code;
        input [63:0] data1;
        input [63:0] data2;
        integer timeout;
        begin
            @(negedge clk);

            instruction = code;
            rs1_data = data1;
            rs2_data = data2;
            instr_valid = 1'b1;

            timeout = 0;
            #1;

            while (instr_ready !== 1'b1 && timeout < 100) begin
                @(negedge clk);
                timeout = timeout + 1;
            end

            if (instr_ready !== 1'b1) begin
                $display("ERROR: Decoder ready timeout!");
                $display("Instruction = %08h", code);
                $fatal(1);
            end

            @(posedge clk);
            #1;

            instr_valid = 1'b0;

            if (illegal_instruction !== 1'b0) begin
                $display("ERROR: Legal instruction marked illegal!");
                $display("Instruction = %08h", code);
                $fatal(1);
            end
        end
    endtask

    task wait_for_done;
        integer timeout;
        begin
            timeout = 0;

            while (done !== 1'b1 && timeout < 500000) begin
                @(negedge clk);
                timeout = timeout + 1;
            end

            if (done !== 1'b1) begin
                $display("ERROR: Accelerator timeout!");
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

        $display("======================================");
        $display("RV64 ASSEMBLER - RTL INTEGRATION TEST");
        $display("======================================");

        $readmemh(
            "results/rv64_custom_instruction_test.hex",
            machine_code
        );

        $display("Loaded machine instructions:");

        for (i = 0; i < 5; i = i + 1) begin
            $display("Instruction %0d: %08h", i, machine_code[i]);

            if (machine_code[i][6:0] !== 7'h0B)
                $fatal(1, "Incorrect opcode!");

            if (machine_code[i][31:25] !== 7'b0000000)
                $fatal(1, "Incorrect funct7!");

            if (machine_code[i][14:12] !== i)
                $fatal(1, "Incorrect funct3!");
        end

        $display("--------------------------------------");
        $display("PASS: All five machine codes validated");

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        // P2LOAD: Message element 0, chunk 0
        send_command(machine_code[0], 64'd1, 64'd0);
        $display("PASS: P2LOAD decoded");

        // P2CFG: Message length = 1
        send_command(machine_code[1], 64'd1, 64'd0);
        $display("PASS: P2CFG decoded");

        // P2START
        send_command(machine_code[2], 64'd0, 64'd0);
        $display("PASS: P2START decoded");

        // Wait for sponge completion
        wait_for_done();
        $display("PASS: Accelerator completed");

        // P2WAIT
        send_command(machine_code[3], 64'd0, 64'd0);
        $display("PASS: P2WAIT decoded");

        // P2READ: Read output chunk 0 into x10
        send_command(machine_code[4], 64'd0, 64'd0);

        if (rd_valid !== 1'b1)
            $fatal(1, "P2READ result is not valid!");

        if (rd_address !== 5'd10)
            $fatal(1, "P2READ destination register mismatch!");

        $display("PASS: P2READ decoded");
        $display("PASS: Destination register = x%0d", rd_address);
        $display("PASS: Read data = %016h", rd_data);

        $display("--------------------------------------");
        $display("Assembler machine code tests: 5 / 5");
        $display("RTL instruction decode tests: 5 / 5");
        $display("Failed: 0");
        $display("SUCCESS: ASSEMBLER-RTL TEST PASSED!");
        $display("======================================");

        $finish;
    end

    initial begin
        #2000000000;
        $display("ERROR: GLOBAL TIMEOUT!");
        $fatal(1);
    end

endmodule
