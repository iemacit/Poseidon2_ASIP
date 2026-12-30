module poseidon2_round_unit_montgomery_fast (
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [253:0] x0,
    input wire [253:0] x1,
    input wire [253:0] x2,

    input wire [253:0] rc0,
    input wire [253:0] rc1,
    input wire [253:0] rc2,

    input wire is_partial,

    output wire [253:0] y0,
    output wire [253:0] y1,
    output wire [253:0] y2,

    output reg busy,
    output reg done
);

    localparam IDLE   = 2'd0;
    localparam LAUNCH = 2'd1;
    localparam WAIT_S = 2'd2;

    reg [1:0] state;
    reg partial_reg;

    wire [253:0] added0, added1, added2;
    wire [253:0] sbox0, sbox1, sbox2;

    wire [253:0] external0, external1, external2;
    wire [253:0] internal0, internal1, internal2;

    wire sbox_done0, sbox_done1, sbox_done2;
    // completion is tracked with done
    /* verilator lint_off UNUSEDSIGNAL */
    wire sbox_busy0, sbox_busy1, sbox_busy2;
    /* verilator lint_on UNUSEDSIGNAL */

    wire sbox_start0, sbox_start1, sbox_start2;

    assign sbox_start0 = (state == LAUNCH);
    assign sbox_start1 = (state == LAUNCH) && !partial_reg;
    assign sbox_start2 = (state == LAUNCH) && !partial_reg;

    field_add add0 (
        .a(x0),
        .b(rc0),
        .result(added0)
    );

    field_add add1 (
        .a(x1),
        .b(rc1),
        .result(added1)
    );

    field_add add2 (
        .a(x2),
        .b(rc2),
        .result(added2)
    );

    poseidon2_sbox_montgomery_fast sbox_unit0 (
        .clk(clk),
        .rst_n(rst_n),
        .start(sbox_start0),
        .x(added0),
        .result(sbox0),
        .busy(sbox_busy0),
        .done(sbox_done0)
    );

    poseidon2_sbox_montgomery_fast sbox_unit1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(sbox_start1),
        .x(added1),
        .result(sbox1),
        .busy(sbox_busy1),
        .done(sbox_done1)
    );

    poseidon2_sbox_montgomery_fast sbox_unit2 (
        .clk(clk),
        .rst_n(rst_n),
        .start(sbox_start2),
        .x(added2),
        .result(sbox2),
        .busy(sbox_busy2),
        .done(sbox_done2)
    );

    poseidon2_external_linear external_layer (
        .x0(sbox0),
        .x1(sbox1),
        .x2(sbox2),
        .y0(external0),
        .y1(external1),
        .y2(external2)
    );

    poseidon2_internal_linear internal_layer (
        .x0(sbox0),
        .x1(x1),
        .x2(x2),
        .y0(internal0),
        .y1(internal1),
        .y2(internal2)
    );

    assign y0 = partial_reg ? internal0 : external0;
    assign y1 = partial_reg ? internal1 : external1;
    assign y2 = partial_reg ? internal2 : external2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            partial_reg <= 1'b0;
            busy <= 1'b0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;

            case (state)

                IDLE: begin
                    busy <= 1'b0;

                    if (start) begin
                        partial_reg <= is_partial;
                        busy <= 1'b1;
                        state <= LAUNCH;
                    end
                end

                LAUNCH: begin
                    state <= WAIT_S;
                end

                WAIT_S: begin
                    if (sbox_done0 &&
                        (partial_reg ||
                         (sbox_done1 && sbox_done2))) begin

                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
