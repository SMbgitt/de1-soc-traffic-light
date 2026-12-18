`timescale 1ns/1ps
module verify(input clk, input reset, output ok);
    wire [6:0] a,b,c,d,e,f;
    traffic_core dut(clk,reset,a,b,c,d,e,f);
    reg [4:0] sec;
    always @(posedge clk)
        if (reset) sec <= 18;
        else if (sec >= 17) sec <= 0;
        else sec <= sec + 1'b1;

    wire [4:0] t = reset || sec == 18 ? 0 : sec;
    wire [62:0] digits = {7'h10,7'h00,7'h78,7'h02,7'h12,7'h19,7'h30,7'h24,7'h79};
    assign ok = a == (t < 9 ? 7'h77 : 7'h7e)
             && b == 7'h7f && c == 7'h40
             && d == digits[(8 - t%9)*7 +: 7]
             && e == (t >= 8 && t < 15 ? 7'h0c : 7'h3f)
             && f == (t < 6 ? 7'h7e : t < 9 ? 7'h3e : t < 15 ? 7'h77 : 7'h3f);
endmodule
