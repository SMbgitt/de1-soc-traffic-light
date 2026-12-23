`timescale 1ns/1ps

module traffic_fsm (
    input wire clk, reset,
    output reg [2:0] car,
    output reg turn, walk,
    output reg [3:0] remaining
);
    localparam Res = 3'd0, Red = 3'd1, RedYellow = 3'd2,
               Turn = 3'd3, Green = 3'd4, Yellow = 3'd5;

    reg [2:0] state, next_state;
    wire [2:0] cnt;
    wire done6 = (cnt == 3'd5);
    wire done2 = (cnt == 3'd1);
    wire done3 = (cnt == 3'd2);
    wire restart = (state != next_state);

    // Independent timing device.
    traffic_timer timer(clk, reset, restart, cnt);

    // 1. State register.
    always @(posedge clk or posedge reset)
    begin
        if (reset) state <= Res;
        else state <= next_state;
    end

    // 2. Explicit transition function.
    always @(*)
    begin
        case (state)
            Res:       next_state = Red;
            Red:       if (done6) next_state = RedYellow;
                       else next_state = Red;
            RedYellow: if (done2) next_state = Turn;
                       else next_state = RedYellow;
            Turn:      next_state = Green;
            Green:     if (done6) next_state = Yellow;
                       else next_state = Green;
            Yellow:    if (done3) next_state = Red;
                       else next_state = Yellow;
            default:   next_state = Res;
        endcase
    end

    // 3. Explicit output function and display decoding.
    always @(*)
    begin
        case (state)
            Res:
            begin
                car = 3'b100;
                walk = 1'b1;
                turn = 1'b0;
                remaining = 4'd9;
            end
            Red:
            begin
                car = 3'b100;
                walk = 1'b1;
                turn = 1'b0;
                remaining = 4'd9 - cnt;
            end
            RedYellow:
            begin
                car = 3'b110;
                walk = 1'b1;
                turn = 1'b0;
                remaining = 4'd3 - cnt;
            end
            Turn:
            begin
                car = 3'b110;
                walk = 1'b1;
                turn = 1'b1;
                remaining = 4'd1;
            end
            Green:
            begin
                car = 3'b001;
                walk = 1'b0;
                turn = 1'b1;
                remaining = 4'd9 - cnt;
            end
            Yellow:
            begin
                car = 3'b010;
                walk = 1'b0;
                turn = 1'b0;
                remaining = 4'd3 - cnt;
            end
            default:
            begin
                car = 3'b100;
                walk = 1'b0;
                turn = 1'b0;
                remaining = 4'd0;
            end
        endcase
    end
endmodule

// Timer has no knowledge of traffic-light states.
module traffic_timer (
    input wire clk, reset, restart,
    output reg [2:0] cnt
);
    always @(posedge clk or posedge reset)
    begin
        if (reset) cnt <= 3'd0;
        else if (restart) cnt <= 3'd0;
        else cnt <= cnt + 3'd1;
    end
endmodule
