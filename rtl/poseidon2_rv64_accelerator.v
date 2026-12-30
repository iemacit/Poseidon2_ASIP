
module poseidon2_rv64_accelerator #(
    parameter MAX_MSG_ELEMENTS = 16
)(
    input wire clk,
    input wire rst_n,

    // RV64 command interface
    input wire cmd_valid,
    input wire [2:0] cmd,
    input wire [63:0] rs1_data,
    // only rs2[9:0] is defined by P2LOAD
    /* verilator lint_off UNUSEDSIGNAL */
    input wire [63:0] rs2_data,
    /* verilator lint_on UNUSEDSIGNAL */

    output reg cmd_ready,
    output reg [63:0] rd_data,
    output reg rd_valid,

    output wire busy,
    output wire done,
    output reg cmd_error
);

    // Custom command codes
    localparam P2LOAD  = 3'b000;
    localparam P2CFG   = 3'b001;
    localparam P2START = 3'b010;
    localparam P2WAIT  = 3'b011;
    localparam P2READ  = 3'b100;

    // Accelerator storage
    reg [MAX_MSG_ELEMENTS*254-1:0] message_reg;
    reg [7:0] message_length_reg;

    reg sponge_start;
    reg active;
    reg operation_done;

    wire [253:0] hash_result;
    // completion is tracked with done
    /* verilator lint_off UNUSEDSIGNAL */
    wire sponge_busy;
    /* verilator lint_on UNUSEDSIGNAL */
    wire sponge_done;


    assign busy = active;
    assign done = operation_done;

    // Command handshake
    always @(*) begin
        case (cmd)
            P2LOAD, P2CFG, P2START:
                cmd_ready = !active;

            P2WAIT, P2READ:
                cmd_ready = operation_done;

            default:
                cmd_ready = 1'b1;
        endcase
    end

    // Poseidon2 Sponge
    poseidon2_sponge_core #(
        .MAX_MSG_ELEMENTS(MAX_MSG_ELEMENTS)
    ) sponge_core (
        .clk(clk),
        .rst_n(rst_n),
        .start(sponge_start),
        .msg_length(message_length_reg),
        .message_data(message_reg),
        .hash_out(hash_result),
        .busy(sponge_busy),
        .done(sponge_done)
    );

    wire [31:0] element_index = {24'd0, rs2_data[7:0]};
    wire [31:0] chunk_index = {30'd0, rs2_data[9:8]};

    // RV64 command execution
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            message_reg       <= 0;
            message_length_reg <= 0;
            sponge_start      <= 0;
            active            <= 0;
            operation_done    <= 0;
            rd_data           <= 0;
            rd_valid          <= 0;
            cmd_error         <= 0;
        end else begin

            sponge_start <= 0;
            rd_valid <= 0;

            // Sponge completion
            if (sponge_done) begin
                active <= 0;
                operation_done <= 1;
            end

            if (cmd_valid && cmd_ready) begin

                case (cmd)

                    // P2LOAD:
                    // rs1_data = 64-bit data
                    // rs2_data[7:0] = element index
                    // rs2_data[9:8] = chunk index

                    P2LOAD: begin
                        
                        

                        if (element_index < MAX_MSG_ELEMENTS) begin

                            if (chunk_index < 3) begin
                                message_reg[
                                    (element_index*254) +
                                    (chunk_index*64) +: 64
                                ] <= rs1_data;
                            end else begin
                                message_reg[
                                    (element_index*254) + 192 +: 62
                                ] <= rs1_data[61:0];
                            end

                            operation_done <= 0;
                        end else begin
                            cmd_error <= 1;
                        end
                    end

                    // P2CFG:
                    // rs1_data[7:0] = message length

                    P2CFG: begin
                        if (rs1_data[7:0] <= MAX_MSG_ELEMENTS) begin
                            message_length_reg <= rs1_data[7:0];
                            operation_done <= 0;
                        end else begin
                            cmd_error <= 1;
                        end
                    end

                    // P2START
                    P2START: begin
                        sponge_start <= 1;
                        active <= 1;
                        operation_done <= 0;
                        cmd_error <= 0;
                    end

                    // P2WAIT:
                    // Accepted only after completion.

                    P2WAIT: begin
                        // No additional action required.
                    end

                    // P2READ:
                    // rs1_data[1:0] = output chunk index

                    P2READ: begin
                        case (rs1_data[1:0])

                            2'd0:
                                rd_data <= hash_result[63:0];

                            2'd1:
                                rd_data <= hash_result[127:64];

                            2'd2:
                                rd_data <= hash_result[191:128];

                            2'd3:
                                rd_data <= {
                                    2'b00,
                                    hash_result[253:192]
                                };

                        endcase

                        rd_valid <= 1;
                    end

                    default: begin
                        cmd_error <= 1;
                    end

                endcase
            end
        end
    end

endmodule
