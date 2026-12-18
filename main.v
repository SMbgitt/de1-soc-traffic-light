`timescale 1ns/1ps
module main #(
    parameter N = 26,
    parameter M = 26'd25_000_000
)(
    input wire clk, reset,
    output wire [6:0] hex5, hex4, hex3, hex2, hex1, hex0
);
    wire clk_1hz;
    count_div2 #(.N(N), .M(M)) div (
        .clk(clk), .sync(clk_1hz), .q()
    );
    traffic_core core (
        .clk(clk_1hz), .reset(reset),
        .hex5(hex5), .hex4(hex4), .hex3(hex3),
        .hex2(hex2), .hex1(hex1), .hex0(hex0)
    );
endmodule

module traffic_core (
    input wire clk, reset,
    output wire [6:0] hex5, hex4, hex3, hex2, hex1, hex0
);
    wire [2:0] car;
    wire turn, walk;
    wire [3:0] remaining;

    traffic_fsm fsm (
        .clk(clk), .reset(reset), .car(car),
        .turn(turn), .walk(walk), .remaining(remaining)
    );
    coder_light lights (
        .car(car), .turn(turn), .walk(walk),
        .hex5(hex5), .hex1(hex1), .hex0(hex0)
    );
    assign hex4 = 7'b1111111;
    coder tens (.data(4'd0), .seg(hex3)); // range 01..09
    coder ones (.data(remaining), .seg(hex2));
endmodule
