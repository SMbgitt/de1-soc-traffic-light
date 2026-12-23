`timescale 1ns/1ps
module traffic_fsm (
    input wire clk, reset,
    output reg [2:0] car,
    output reg turn, walk,
    output reg [3:0] remaining
);
    reg [2:0] state;
    reg [2:0] cnt;
    parameter Res = 0, Red = 1, RedYellow = 2,
              Turn = 3, Green = 4, Yellow = 5;

    // 1. State transitions.
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            state <= Res;
        else
        begin
            case (state)
                Res: state <= Red;
                Red: if (cnt == 3'd5) state <= RedYellow;
                RedYellow: if (cnt == 3'd1) state <= Turn;
                Turn: state <= Green;
                Green: if (cnt == 3'd5) state <= Yellow;
                Yellow: if (cnt == 3'd2) state <= Red;
                default: state <= Res;
            endcase
        end
    end

    // 2. Actions in each state (registered outputs).
    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            cnt <= 3'd0;
            car <= 3'b100;
            walk <= 1'b1;
            turn <= 1'b0;
            remaining <= 4'd9;
        end
        else
        begin
            case (state)
                Res:
                begin
                    cnt <= 3'd0;
                    car <= 3'b100;
                    walk <= 1'b1;
                    turn <= 1'b0;
                    remaining <= 4'd9;
                end
                Red:
                begin
                    if (cnt == 3'd5)
                        cnt <= 3'd0;
                    else
                        cnt <= cnt + 3'd1;
                    car <= 3'b100;
                    walk <= 1'b1;
                    turn <= 1'b0;
                    remaining <= 4'd9 - cnt;
                end
                RedYellow:
                begin
                    if (cnt == 3'd1)
                        cnt <= 3'd0;
                    else
                        cnt <= cnt + 3'd1;
                    car <= 3'b110;
                    walk <= 1'b1;
                    turn <= 1'b0;
                    remaining <= 4'd3 - cnt;
                end
                Turn:
                begin
                    cnt <= 3'd0;
                    car <= 3'b110;
                    walk <= 1'b1;
                    turn <= 1'b1;
                    remaining <= 4'd1;
                end
                Green:
                begin
                    if (cnt == 3'd5)
                        cnt <= 3'd0;
                    else
                        cnt <= cnt + 3'd1;
                    car <= 3'b001;
                    walk <= 1'b0;
                    turn <= 1'b1;
                    remaining <= 4'd9 - cnt;
                end
                Yellow:
                begin
                    if (cnt == 3'd2)
                        cnt <= 3'd0;
                    else
                        cnt <= cnt + 3'd1;
                    car <= 3'b010;
                    walk <= 1'b0;
                    turn <= 1'b0;
                    remaining <= 4'd3 - cnt;
                end
                default:
                begin
                    cnt <= 3'd0;
                    car <= 3'b100;
                    walk <= 1'b0;
                    turn <= 1'b0;
                    remaining <= 4'd0;
                end
            endcase
        end
    end
endmodule
