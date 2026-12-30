module poseidon2_sponge_core #(
    parameter MAX_MSG_ELEMENTS = 16
)(
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [7:0] msg_length,
    input wire [MAX_MSG_ELEMENTS*254-1:0] message_data,

    output reg [253:0] hash_out,
    output reg busy,
    output reg done
);

    localparam IDLE       = 3'd0;
    localparam ABSORB     = 3'd1;
    localparam WAIT_PERM  = 3'd2;

    reg [2:0] control_state;

    reg [MAX_MSG_ELEMENTS*254-1:0] message_reg;
    reg [7:0] message_length_reg;

    reg [7:0] block_index;
    reg [7:0] total_blocks;

    reg [253:0] state0;
    reg [253:0] state1;
    reg [253:0] state2;

    reg [253:0] perm_in0;
    reg [253:0] perm_in1;
    reg [253:0] perm_in2;

    reg permutation_start;

    wire [253:0] block0;
    wire [253:0] block1;

    wire [253:0] absorb0;
    wire [253:0] absorb1;

    wire [253:0] perm_out0;
    wire [253:0] perm_out1;
    wire [253:0] perm_out2;

    // completion is tracked with done
    /* verilator lint_off UNUSEDSIGNAL */
    wire permutation_busy;
    /* verilator lint_on UNUSEDSIGNAL */
    wire permutation_done;

    integer element0_index;
    integer element1_index;

    reg [253:0] selected_block0;
    reg [253:0] selected_block1;

    // Select the current two-element message block.
    always @(*) begin

        element0_index = block_index * 2;
        element1_index = element0_index + 1;

        selected_block0 = 254'd0;
        selected_block1 = 254'd0;

        if (element0_index < message_length_reg) begin
            if (element0_index < MAX_MSG_ELEMENTS)
                selected_block0 =
                    message_reg[(element0_index * 254) +: 254];
        end
        else if (element0_index == {24'd0, message_length_reg}) begin
            selected_block0 = 254'd1;
        end

        if (element1_index < message_length_reg) begin
            if (element1_index < MAX_MSG_ELEMENTS)
                selected_block1 =
                    message_reg[(element1_index * 254) +: 254];
        end
        else if (element1_index == {24'd0, message_length_reg}) begin
            selected_block1 = 254'd1;
        end

    end

    assign block0 = selected_block0;
    assign block1 = selected_block1;

    // Absorb message block into the rate portion.
    field_add add_block0 (
        .a(state1),
        .b(block0),
        .result(absorb0)
    );

    field_add add_block1 (
        .a(state2),
        .b(block1),
        .result(absorb1)
    );

    // Existing fast Montgomery Poseidon2 permutation core.
    poseidon2_iterative_core_montgomery_fast permutation_core (
        .clk(clk),
        .rst_n(rst_n),
        .start(permutation_start),

        .in0(perm_in0),
        .in1(perm_in1),
        .in2(perm_in2),

        .out0(perm_out0),
        .out1(perm_out1),
        .out2(perm_out2),

        .busy(permutation_busy),
        .done(permutation_done)
    );

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            control_state <= IDLE;

            message_reg <= 0;
            message_length_reg <= 0;

            block_index <= 0;
            total_blocks <= 0;

            state0 <= 0;
            state1 <= 0;
            state2 <= 0;

            perm_in0 <= 0;
            perm_in1 <= 0;
            perm_in2 <= 0;

            permutation_start <= 0;

            hash_out <= 0;
            busy <= 0;
            done <= 0;

        end
        else begin

            done <= 0;
            permutation_start <= 0;

            case (control_state)

                IDLE: begin

                    busy <= 0;

                    if (start) begin

                        message_reg <= message_data;
                        message_length_reg <= msg_length;

                        block_index <= 0;

                        // One extra padding element is always appended.
                        // Round up to the next two-element block.
                        total_blocks <= (msg_length + 2) / 2;

                        state0 <= 0;
                        state1 <= 0;
                        state2 <= 0;

                        busy <= 1;
                        control_state <= ABSORB;

                    end

                end

                ABSORB: begin

                    perm_in0 <= state0;
                    perm_in1 <= absorb0;
                    perm_in2 <= absorb1;

                    permutation_start <= 1;

                    control_state <= WAIT_PERM;

                end

                WAIT_PERM: begin

                    if (permutation_done) begin

                        state0 <= perm_out0;
                        state1 <= perm_out1;
                        state2 <= perm_out2;

                        if (block_index + 1 >= total_blocks) begin

                            hash_out <= perm_out1;

                            busy <= 0;
                            done <= 1;

                            control_state <= IDLE;

                        end
                        else begin

                            block_index <= block_index + 1'b1;

                            control_state <= ABSORB;

                        end

                    end

                end

                default: begin

                    control_state <= IDLE;
                    busy <= 0;
                    permutation_start <= 0;

                end

            endcase

        end

    end

endmodule
