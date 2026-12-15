`timescale 1ns/1ps
module main #(
    parameter N = 26,
    parameter M = 26'd25_000_000
)(
    input wire clk, reset,
    output wire [6:0] hex5, hex4, hex3, hex2, hex1, hex0
);
    wire clk_lw;
    wire [N-1:0] q;
    wire [1:0] state;
    wire [3:0] remaining;

    count_div2 #(.N(N), .M(M)) div (
        .clk(clk), .sync(clk_lw), .q(q)
    );

    // The original divider runs continuously. Its phase repeats every 2*M clocks.
    // Remember the phase at reset so the first second is also a full period.
    reg [N:0] start_phase = 0;
    always @(posedge clk)
        if (reset) start_phase <= {clk_lw, q};
    wire tick = !reset && ({clk_lw, q} == start_phase);

    traffic_fsm fsm (
        .clk(clk), .reset(reset), .tick(tick),
        .state(state), .remaining(remaining)
    );
    coder dec_time (.data(remaining), .seg(hex4));
    coder_light lights (.state(state), .hex5(hex5), .hex2(hex2),
                        .hex1(hex1), .hex0(hex0));
    assign hex3 = 7'b1111111;
endmodule