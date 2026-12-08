module field_mul_montgomery (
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

    wire [257:0] selected_a;
    wire [257:0] add_result;
    wire [257:0] corrected_result;
    wire [257:0] shifted_result;

    assign selected_a = b_reg[bit_index] ? a_reg : 258'd0;

    assign add_result = t_reg + selected_a;

    assign corrected_result =
        add_result[0] ? (add_result + P_EXT) : add_result;

    assign shifted_result = corrected_result >> 1;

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
                t_reg <= shifted_result;

                if (bit_index == 8'd255) begin
                    if (shifted_result >= P_EXT)
                        result <= shifted_result - P_EXT;
                    else
                        result <= shifted_result;

                    busy <= 1'b0;
                    done <= 1'b1;
                end
                else begin
                    bit_index <= bit_index + 1'b1;
                end
            end
        end
    end

endmodule
