module poseidon2_iterative_core_montgomery_fast (
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [253:0] in0,
    input wire [253:0] in1,
    input wire [253:0] in2,

    output reg [253:0] out0,
    output reg [253:0] out1,
    output reg [253:0] out2,

    output reg busy,
    output reg done
);

    localparam IDLE        = 2'd0;
    localparam ROUND_START = 2'd1;
    localparam ROUND_WAIT  = 2'd2;

    reg [1:0] control_state;
    reg [5:0] round_index;

    reg [253:0] state0;
    reg [253:0] state1;
    reg [253:0] state2;

    wire [253:0] init0, init1, init2;
    wire [253:0] rc0, rc1, rc2;
    wire [253:0] next0, next1, next2;

    wire is_partial;
    // completion is tracked with done
    /* verilator lint_off UNUSEDSIGNAL */
    wire round_busy;
    /* verilator lint_on UNUSEDSIGNAL */
    wire round_done;
    wire round_start;

    assign round_start = (control_state == ROUND_START);

    assign is_partial =
        (round_index >= 6'd4) &&
        (round_index < 6'd60);

    poseidon2_external_linear initial_linear (
        .x0(in0),
        .x1(in1),
        .x2(in2),
        .y0(init0),
        .y1(init1),
        .y2(init2)
    );

    poseidon2_round_constants constants_unit (
        .round_index(round_index),
        .rc0(rc0),
        .rc1(rc1),
        .rc2(rc2)
    );

    poseidon2_round_unit_montgomery_fast round_unit (
        .clk(clk),
        .rst_n(rst_n),
        .start(round_start),

        .x0(state0),
        .x1(state1),
        .x2(state2),

        .rc0(rc0),
        .rc1(rc1),
        .rc2(rc2),

        .is_partial(is_partial),

        .y0(next0),
        .y1(next1),
        .y2(next2),

        .busy(round_busy),
        .done(round_done)
    );

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            control_state <= IDLE;
            round_index <= 0;

            state0 <= 0;
            state1 <= 0;
            state2 <= 0;

            out0 <= 0;
            out1 <= 0;
            out2 <= 0;

            busy <= 0;
            done <= 0;
        end
        else begin
            done <= 0;

            case (control_state)

                IDLE: begin
                    busy <= 0;

                    if (start) begin
                        state0 <= init0;
                        state1 <= init1;
                        state2 <= init2;

                        round_index <= 0;

                        busy <= 1;
                        control_state <= ROUND_START;
                    end
                end

                ROUND_START: begin
                    control_state <= ROUND_WAIT;
                end

                ROUND_WAIT: begin
                    if (round_done) begin
                        state0 <= next0;
                        state1 <= next1;
                        state2 <= next2;

                        if (round_index == 6'd63) begin
                            out0 <= next0;
                            out1 <= next1;
                            out2 <= next2;

                            busy <= 0;
                            done <= 1;

                            control_state <= IDLE;
                        end
                        else begin
                            round_index <= round_index + 1'b1;
                            control_state <= ROUND_START;
                        end
                    end
                end

                default: begin
                    control_state <= IDLE;
                    busy <= 0;
                end

            endcase
        end
    end

endmodule
