`timescale 1ns/1ps
module coder_light (
    input wire [2:0] car,
    input wire turn, walk,
    output wire [6:0] hex5, hex1, hex0
);
    // Active low gfedcba: a = top, g = middle, d = bottom.
    assign hex0 = {~car[1], 2'b11, ~car[0], 2'b11, ~car[2]};
    assign hex1 = turn ? 7'b0001100 : 7'b0111111; // P or dash
    assign hex5 = walk ? 7'b1110111 : 7'b1111110;
endmodule
