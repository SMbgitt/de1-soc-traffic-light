`timescale 1ns/1ps
module traffic_fsm(
    input wire clk, reset, tick,
    output reg [1:0] state,
    output wire [3:0] remaining
);
    localparam RED = 2'd0, RED_YELLOW = 2'd1, TURN = 2'd2, GREEN = 2'd3;

    // Load the pedestrian countdown on reset and on each change of colour.
    wire reload = reset || (tick && remaining == 1);
    wire [3:0] duration = (!reset && state == RED) ? 4'd9 : 4'd6;
    count_par #(.N(4)) timer (
        .clk(clk), .reset(1'b1), .res(1'b0), .ena(tick),
        .rev(1'b1), .load(reload), .d(duration), .q(remaining)
    );

    always @(posedge clk)
    begin
        if (reset)
            state <= RED;
        else if (tick)
        begin
            case (state)
                RED:        if (remaining == 1) state <= RED_YELLOW;
                RED_YELLOW: if (remaining == 8) state <= TURN;
                TURN:       state <= GREEN;
                GREEN:      if (remaining == 1) state <= RED;
                default:    state <= RED;
            endcase
        end
    end
endmodule