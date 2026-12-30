module poseidon2_sbox_montgomery_fast (
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire [253:0] x,

    output reg [253:0] result,
    output reg busy,
    output reg done
);

    localparam [253:0] R2 =
        254'h0216d0b17f4e44a58c49833d53bb808553fe3ab1e35c59e31bb8e645ae216da7;

    localparam [253:0] ONE = 254'd1;

    localparam IDLE          = 4'd0;
    localparam CONVERT_START = 4'd1;
    localparam CONVERT_WAIT  = 4'd2;
    localparam SQUARE1_START = 4'd3;
    localparam SQUARE1_WAIT  = 4'd4;
    localparam SQUARE2_START = 4'd5;
    localparam SQUARE2_WAIT  = 4'd6;
    localparam SQUARE3_START = 4'd7;
    localparam SQUARE3_WAIT  = 4'd8;
    localparam OUTPUT_START  = 4'd9;
    localparam OUTPUT_WAIT   = 4'd10;

    reg [3:0] state;

    reg [253:0] x_reg;
    reg [253:0] x_mont;
    reg [253:0] x2_mont;
    reg [253:0] x4_mont;
    reg [253:0] x5_mont;

    reg [253:0] mul_a;
    reg [253:0] mul_b;

    wire [253:0] mul_result;
    reg mul_start;
    // completion is tracked with done
    /* verilator lint_off UNUSEDSIGNAL */
    wire mul_busy;
    /* verilator lint_on UNUSEDSIGNAL */
    wire mul_done;

    // Yeni hýzlý Montgomery çarpýcýsý
    field_mul_montgomery_fast montgomery_unit (
        .clk(clk),
        .rst_n(rst_n),
        .start(mul_start),
        .a(mul_a),
        .b(mul_b),
        .result(mul_result),
        .busy(mul_busy),
        .done(mul_done)
    );

    always @(*) begin
        mul_start = 1'b0;
        mul_a = 254'd0;
        mul_b = 254'd0;

        case (state)

            CONVERT_START: begin
                mul_start = 1'b1;
                mul_a = x_reg;
                mul_b = R2;
            end

            SQUARE1_START: begin
                mul_start = 1'b1;
                mul_a = x_mont;
                mul_b = x_mont;
            end

            SQUARE2_START: begin
                mul_start = 1'b1;
                mul_a = x2_mont;
                mul_b = x2_mont;
            end

            SQUARE3_START: begin
                mul_start = 1'b1;
                mul_a = x4_mont;
                mul_b = x_mont;
            end

            OUTPUT_START: begin
                mul_start = 1'b1;
                mul_a = x5_mont;
                mul_b = ONE;
            end

            default: begin
                mul_start = 1'b0;
            end

        endcase
    end

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            state <= IDLE;

            x_reg <= 0;
            x_mont <= 0;
            x2_mont <= 0;
            x4_mont <= 0;
            x5_mont <= 0;

            result <= 0;
            busy <= 0;
            done <= 0;
        end

        else begin
            done <= 0;

            case (state)

                IDLE: begin
                    busy <= 0;

                    if (start) begin
                        x_reg <= x;
                        busy <= 1;
                        state <= CONVERT_START;
                    end
                end

                CONVERT_START:
                    state <= CONVERT_WAIT;

                CONVERT_WAIT: begin
                    if (mul_done) begin
                        x_mont <= mul_result;
                        state <= SQUARE1_START;
                    end
                end

                SQUARE1_START:
                    state <= SQUARE1_WAIT;

                SQUARE1_WAIT: begin
                    if (mul_done) begin
                        x2_mont <= mul_result;
                        state <= SQUARE2_START;
                    end
                end

                SQUARE2_START:
                    state <= SQUARE2_WAIT;

                SQUARE2_WAIT: begin
                    if (mul_done) begin
                        x4_mont <= mul_result;
                        state <= SQUARE3_START;
                    end
                end

                SQUARE3_START:
                    state <= SQUARE3_WAIT;

                SQUARE3_WAIT: begin
                    if (mul_done) begin
                        x5_mont <= mul_result;
                        state <= OUTPUT_START;
                    end
                end

                OUTPUT_START:
                    state <= OUTPUT_WAIT;

                OUTPUT_WAIT: begin
                    if (mul_done) begin
                        result <= mul_result;
                        busy <= 0;
                        done <= 1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    busy <= 0;
                end

            endcase
        end
    end

endmodule
