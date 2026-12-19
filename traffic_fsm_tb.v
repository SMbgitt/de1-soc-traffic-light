`timescale 1ns / 100ps

module traffic_fsm_tb;
    localparam T = 20;
    reg clk;
    reg reset;
    wire [2:0] car;
    wire turn, walk;
    wire [3:0] remaining;

    traffic_fsm dut (
        .clk(clk), .reset(reset), .car(car),
        .turn(turn), .walk(walk), .remaining(remaining)
    );

    initial clk = 1'b0;
    always #(T / 2) clk = ~clk;

    initial
    begin
        reset = 1'b1;
        #(T * 2);
        @(negedge clk);
        reset = 1'b0;
        repeat (47) @(posedge clk);

        @(negedge clk);
        reset = 1'b1;
        #(T * 2);
        @(negedge clk);
        reset = 1'b0;
        repeat (18) @(posedge clk);
        @(negedge clk);
        $stop;
    end
endmodule
