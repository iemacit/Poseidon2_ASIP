`timescale 1ns/1ps
module tb_units;
    localparam N = 100000, NM = 10000;
    localparam [253:0] P = 254'h30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;
    reg clk = 0, rst_n = 0, start = 0;
    reg [253:0] a, b, ma, mb;
    wire [253:0] ya, ys, ym;
    wire busy, done;
    reg [255:0] va [0:3*N-1];
    reg [255:0] vs [0:3*N-1];
    reg [255:0] vm [0:3*NM-1];
    integer i, k, ea = 0, es = 0, em = 0, hit;
    integer cross_add [0:8], cross_sub [0:8];
    integer add_wrap = 0, add_nowrap = 0, add_eqp = 0, sub_borrow = 0, sub_noborrow = 0, sub_equal = 0;
    integer m_sub = 0, m_nosub = 0, m_zero = 0;

    field_add u_add (.a(a), .b(b), .result(ya));
    field_sub u_sub (.a(a), .b(b), .result(ys));
    field_mul_montgomery_fast u_mul (.clk(clk), .rst_n(rst_n), .start(start),
        .a(ma), .b(mb), .result(ym), .busy(busy), .done(done));
    always #5 clk = ~clk;

    function integer cls(input [253:0] x);
        cls = (x == 0) ? 0 : (x == P - 1) ? 2 : 1;
    endfunction
    // final conditional subtraction observed inside the multiplier
    always @(posedge clk)
        if (u_mul.busy && u_mul.bit_index == 8'd254) begin
            if (u_mul.shifted_result2 >= {4'b0, P}) m_sub = m_sub + 1;
            else m_nosub = m_nosub + 1;
        end

    initial begin
        $readmemh("verif/add.hex", va);
        $readmemh("verif/sub.hex", vs);
        $readmemh("verif/mont.hex", vm);
        for (k = 0; k < 9; k = k + 1) begin cross_add[k] = 0; cross_sub[k] = 0; end
        for (i = 0; i < N; i = i + 1) begin
            a = va[3*i][253:0]; b = va[3*i+1][253:0]; #1;
            if (ya !== va[3*i+2][253:0]) ea = ea + 1;
            k = 3*cls(a) + cls(b); cross_add[k] = cross_add[k] + 1;
            if ({1'b0, a} + {1'b0, b} >= {1'b0, P}) add_wrap = add_wrap + 1; else add_nowrap = add_nowrap + 1;
            if ({1'b0, a} + {1'b0, b} == {1'b0, P}) add_eqp = add_eqp + 1;
            a = vs[3*i][253:0]; b = vs[3*i+1][253:0]; #1;
            if (ys !== vs[3*i+2][253:0]) es = es + 1;
            k = 3*cls(a) + cls(b); cross_sub[k] = cross_sub[k] + 1;
            if (a < b) sub_borrow = sub_borrow + 1; else sub_noborrow = sub_noborrow + 1;
            if (a == b) sub_equal = sub_equal + 1;
        end
        repeat (3) @(negedge clk);
        rst_n = 1;
        for (i = 0; i < NM; i = i + 1) begin
            @(negedge clk); ma = vm[3*i][253:0]; mb = vm[3*i+1][253:0]; start = 1;
            @(negedge clk); start = 0;
            k = 0;
            while (done !== 1'b1 && k < 200) begin @(negedge clk); k = k + 1; end
            if (done !== 1'b1 || ym !== vm[3*i+2][253:0]) em = em + 1;
            if (ym == 0) m_zero = m_zero + 1;
        end
        hit = (add_wrap > 0) + (add_nowrap > 0) + (add_eqp > 0) + (sub_borrow > 0) + (sub_noborrow > 0)
            + (sub_equal > 0) + (m_sub > 0) + (m_nosub > 0) + (m_zero > 0);
        for (k = 0; k < 9; k = k + 1) hit = hit + (cross_add[k] > 0) + (cross_sub[k] > 0);
        $display("field_add vectors=%0d mismatches=%0d", N, ea);
        $display("field_sub vectors=%0d mismatches=%0d", N, es);
        $display("montgomery_fast vectors=%0d mismatches=%0d", NM, em);
        $display("add: wrap=%0d nowrap=%0d sum_eq_p=%0d", add_wrap, add_nowrap, add_eqp);
        $display("sub: borrow=%0d noborrow=%0d equal=%0d", sub_borrow, sub_noborrow, sub_equal);
        $display("mont: final_sub=%0d no_sub=%0d zero_result=%0d", m_sub, m_nosub, m_zero);
        for (k = 0; k < 9; k = k + 1) $display("cross[%0d] add=%0d sub=%0d", k, cross_add[k], cross_sub[k]);
        $display("coverage bins hit=%0d/27", hit);
        if (ea + es + em == 0 && hit == 27) $display("PASS"); else $display("FAIL");
        $finish;
    end
endmodule
