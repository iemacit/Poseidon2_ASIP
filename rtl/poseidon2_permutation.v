module poseidon2_permutation (
    input  wire [253:0] in0,
    input  wire [253:0] in1,
    input  wire [253:0] in2,

    output wire [253:0] out0,
    output wire [253:0] out1,
    output wire [253:0] out2
);

    wire [253:0] state0 [0:64];
    wire [253:0] state1 [0:64];
    wire [253:0] state2 [0:64];

    wire [253:0] initial0;
    wire [253:0] initial1;
    wire [253:0] initial2;

    poseidon2_external_linear initial_linear (
        .x0(in0),
        .x1(in1),
        .x2(in2),
        .y0(initial0),
        .y1(initial1),
        .y2(initial2)
    );

    assign state0[0] = initial0;
    assign state1[0] = initial1;
    assign state2[0] = initial2;

    genvar r;

    generate
        for (r = 0; r < 64; r = r + 1) begin : ROUND_GEN

            localparam [5:0] ROUND_INDEX = r;

            wire [253:0] rc0;
            wire [253:0] rc1;
            wire [253:0] rc2;

            poseidon2_round_constants round_constants (
                .round_index(ROUND_INDEX),
                .rc0(rc0),
                .rc1(rc1),
                .rc2(rc2)
            );

            if (r < 4 || r >= 60) begin : FULL_ROUND

                poseidon2_full_round full_round (
                    .x0(state0[r]),
                    .x1(state1[r]),
                    .x2(state2[r]),
                    .rc0(rc0),
                    .rc1(rc1),
                    .rc2(rc2),
                    .y0(state0[r+1]),
                    .y1(state1[r+1]),
                    .y2(state2[r+1])
                );

            end else begin : PARTIAL_ROUND

                poseidon2_partial_round partial_round (
                    .x0(state0[r]),
                    .x1(state1[r]),
                    .x2(state2[r]),
                    .rc0(rc0),
                    .y0(state0[r+1]),
                    .y1(state1[r+1]),
                    .y2(state2[r+1])
                );

            end

        end
    endgenerate

    assign out0 = state0[64];
    assign out1 = state1[64];
    assign out2 = state2[64];

endmodule
