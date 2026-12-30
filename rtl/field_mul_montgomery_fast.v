module field_mul_montgomery_fast (
    input wire clk,
    input wire rst_n,
    input wire start,

    input wire [253:0] a,
    input wire [253:0] b,

    output reg [253:0] result,
    output reg busy,
    output reg done
);

    localparam [257:0] P_EXT =
        258'h030644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    reg [257:0] a_reg;
    reg [255:0] b_reg;
    reg [257:0] t_reg;

    reg [7:0] bit_index;

    wire [257:0] selected_a1;
    wire [257:0] add_result1;
    wire [257:0] corrected_result1;
    wire [257:0] shifted_result1;

    wire [257:0] selected_a2;
    wire [257:0] add_result2;
    wire [257:0] corrected_result2;
    wire [257:0] shifted_result2;

    // Birinci bit
    assign selected_a1 =
        b_reg[bit_index] ? a_reg : 258'd0;

    assign add_result1 = t_reg + selected_a1;

    assign corrected_result1 =
        add_result1[0] ? (add_result1 + P_EXT) : add_result1;

    assign shifted_result1 = corrected_result1 >> 1;

    // Ýkinci bit
    assign selected_a2 =
        b_reg[bit_index + 8'd1] ? a_reg : 258'd0;

    assign add_result2 = shifted_result1 + selected_a2;

    assign corrected_result2 =
        add_result2[0] ? (add_result2 + P_EXT) : add_result2;

    assign shifted_result2 = corrected_result2 >> 1;

    // upper bits are zero after reduction
    /* verilator lint_off UNUSEDSIGNAL */
    wire [257:0] reduced_result = shifted_result2 - P_EXT;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_reg <= 258'd0;
            b_reg <= 256'd0;
            t_reg <= 258'd0;

            bit_index <= 8'd0;

            result <= 254'd0;
            busy <= 1'b0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (start && !busy) begin
                a_reg <= {{4{1'b0}}, a};
                b_reg <= {{2{1'b0}}, b};
                t_reg <= 258'd0;

                bit_index <= 8'd0;
                busy <= 1'b1;
            end
            else if (busy) begin
                t_reg <= shifted_result2;

                if (bit_index == 8'd254) begin
                    if (shifted_result2 >= P_EXT)
                        result <= reduced_result[253:0];
                    else
                        result <= shifted_result2[253:0];

                    busy <= 1'b0;
                    done <= 1'b1;
                end
                else begin
                    bit_index <= bit_index + 8'd2;
                end
            end
        end
    end

endmodule
