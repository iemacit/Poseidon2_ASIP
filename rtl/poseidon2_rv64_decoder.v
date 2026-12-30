
module poseidon2_rv64_decoder #(
    parameter MAX_MSG_ELEMENTS = 16
)(
    input wire clk,
    input wire rst_n,

    input wire instr_valid,
    // rs1/rs2 index bits are read by the CPU register file, not here
    /* verilator lint_off UNUSEDSIGNAL */
    input wire [31:0] instruction,
    /* verilator lint_on UNUSEDSIGNAL */

    input wire [63:0] rs1_data,
    input wire [63:0] rs2_data,

    output wire instr_ready,

    output wire [63:0] rd_data,
    output wire rd_valid,
    output reg [4:0] rd_address,

    output wire busy,
    output wire done,

    output reg illegal_instruction
);

    localparam CUSTOM_0 = 7'h0B;

    wire is_custom;
    wire is_supported;

    wire [2:0] funct3;
    wire [6:0] funct7;

    wire cmd_ready;
    wire [63:0] accelerator_rd_data;
    wire accelerator_rd_valid;
    wire cmd_error;

    assign is_custom = (instruction[6:0] == CUSTOM_0);

    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    assign is_supported =
        is_custom &&
        (funct7 == 7'b0000000) &&
        (funct3 <= 3'b100);

    assign instr_ready =
        is_supported ? cmd_ready :
        is_custom ? 1'b1 : 1'b0;

    // Only supported custom-0 instructions reach the accelerator.
    wire cmd_valid = instr_valid && is_supported;

    poseidon2_rv64_accelerator #(
        .MAX_MSG_ELEMENTS(MAX_MSG_ELEMENTS)
    ) accelerator (
        .clk(clk),
        .rst_n(rst_n),

        .cmd_valid(cmd_valid),
        .cmd(funct3),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),

        .cmd_ready(cmd_ready),
        .rd_data(accelerator_rd_data),
        .rd_valid(accelerator_rd_valid),

        .busy(busy),
        .done(done),
        .cmd_error(cmd_error)
    );

    assign rd_data = accelerator_rd_data;
    assign rd_valid = accelerator_rd_valid;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_address <= 0;
            illegal_instruction <= 0;
        end else begin
            illegal_instruction <= 0;

            if (instr_valid && instr_ready) begin

                if (is_custom && !is_supported) begin
                    illegal_instruction <= 1;
                end

                if (is_supported &&
                    funct3 == 3'b100 &&
                    cmd_ready) begin
                    rd_address <= instruction[11:7];
                end

                if (cmd_error) begin
                    illegal_instruction <= 1;
                end
            end
        end
    end

endmodule
