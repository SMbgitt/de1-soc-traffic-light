`timescale 1ns/1ps
module traffic_fsm (
    input  wire       clk,       // 1 Hz
    input  wire       reset,     // SW9, active high
    output reg  [2:0] car,       // {red, yellow, green}
    output reg        turn,
    output reg        walk,
    output reg  [3:0] remaining
);
    reg [2:0] state;
    reg [2:0] cnt;

    localparam Res       = 3'd0,
               Red       = 3'd1,
               RedYellow = 3'd2,
               Turn      = 3'd3,
               Green     = 3'd4,
               Yellow    = 3'd5;

    // 1. State transitions. Hold state until the last second of the phase.
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            state <= Res;
        else
        begin
            case (state)
                Res:       state <= Red;
                Red:       if (cnt == 3'd5) state <= RedYellow;
                RedYellow: if (cnt == 3'd1) state <= Turn;
                Turn:      state <= Green;
                Green:     if (cnt == 3'd5) state <= Yellow;
                Yellow:    if (cnt == 3'd2) state <= Red;
                default:   state <= Res;
            endcase
        end
    end

    // 2. Elapsed seconds within the current state, starting at zero.
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            cnt <= 3'd0;
        else
        begin
            case (state)
                Red, Green: cnt <= (cnt == 3'd5) ? 3'd0 : cnt + 3'd1;
                RedYellow:  cnt <= (cnt == 3'd1) ? 3'd0 : cnt + 3'd1;
                Yellow:     cnt <= (cnt == 3'd2) ? 3'd0 : cnt + 3'd1;
                default:    cnt <= 3'd0; // Res and Turn
            endcase
        end
    end

    // 3. Moore outputs and time until the pedestrian signal changes.
    always @(*)
    begin
        car = 3'b100;
        walk = 1'b0;
        turn = 1'b0;
        remaining = 4'd0;
        case (state)
            Res, Red:
            begin
                walk = 1'b1;
                remaining = 4'd9 - {1'b0, cnt};
            end
            RedYellow:
            begin
                car = 3'b110;
                walk = 1'b1;
                remaining = 4'd3 - {1'b0, cnt};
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
                turn = 1'b1;
                remaining = 4'd9 - {1'b0, cnt};
            end
            Yellow:
            begin
                car = 3'b010;
                remaining = 4'd3 - {1'b0, cnt};
            end
            default: car = 3'b100;
        endcase
    end
endmodule
