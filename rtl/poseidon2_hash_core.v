module poseidon2_hash_core (
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [253:0] msg0,
    input wire [253:0] msg1,

    output reg [253:0] hash_out,
    output reg busy,
    output reg done
);

    localparam IDLE = 1'b0;
    localparam WAIT_PERMUTATION = 1'b1;

    reg control_state;
    reg permutation_start;

    wire [253:0] perm_out0;
    wire [253:0] perm_out1;
    wire [253:0] perm_out2;

    wire permutation_busy;
    wire permutation_done;

    poseidon2_iterative_core_montgomery_fast permutation_core (
        .clk(clk),
        .rst_n(rst_n),
        .start(permutation_start),

        .in0(254'd0),
        .in1(msg0),
        .in2(msg1),

        .out0(perm_out0),
        .out1(perm_out1),
        .out2(perm_out2),

        .busy(permutation_busy),
        .done(permutation_done)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            control_state <= IDLE;
            permutation_start <= 1'b0;

            hash_out <= 254'd0;
            busy <= 1'b0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            permutation_start <= 1'b0;

            case (control_state)

                IDLE: begin
                    busy <= 1'b0;

                    if (start) begin
                        permutation_start <= 1'b1;
                        busy <= 1'b1;
                        control_state <= WAIT_PERMUTATION;
                    end
                end

                WAIT_PERMUTATION: begin
                    if (permutation_done) begin
                        hash_out <= perm_out1;

                        busy <= 1'b0;
                        done <= 1'b1;

                        control_state <= IDLE;
                    end
                end

                default: begin
                    control_state <= IDLE;
                    permutation_start <= 1'b0;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
