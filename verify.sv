module verify(input clk, input reset, output ok);
    wire [6:0] a,b,c,d,e,f;
    main #(.N(4), .M(4'd2)) dut(clk,reset,a,b,c,d,e,f);
    reg [5:0] t;
    always @(posedge clk)
        if (reset || t == 59) t <= 0;
        else t <= t + 1'b1;
    wire [3:0] n = (t < 24) ? 6 - t[5:2] : 15 - t[5:2];
    wire [62:0] digits = {7'h10,7'h00,7'h78,7'h02,7'h12,7'h19,7'h30,7'h24,7'h79};
    assign ok = a == (t < 24 ? 7'h02 : 7'h2f)
             && b == digits[(n-1)*7 +: 7] && c == 7'h7f
             && d == (t < 36 ? 7'h2f : 7'h02)
             && e == (t >= 24 && t < 36 ? 7'h11 : 7'h7f)
             && f == (t >= 32 ? 7'h0c : 7'h7f);
endmodule

