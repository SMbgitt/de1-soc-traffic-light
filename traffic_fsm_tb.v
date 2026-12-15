`timescale 1ns/1ps
module traffic_fsm_tb;
    reg clk = 0, reset = 1, tick = 0;
    wire [1:0] state;
    wire [3:0] remaining;
    integer i, errors;
    always #10 clk = ~clk;
    traffic_fsm dut(clk,reset,tick,state,remaining);

    task check;
        input integer sec;
        reg [1:0] phase;
        reg [3:0] left;
        begin
            phase = sec < 6 ? 0 : sec < 8 ? 1 : sec < 9 ? 2 : 3;
            left = sec < 6 ? 6-sec : 15-sec;
            if ({state,remaining} !== {phase,left}) begin
                errors = errors + 1;
                $display("FAIL sec=%0d state=%d remaining=%d",sec,state,remaining);
            end
        end
    endtask
    initial begin
        errors = 0;
        @(negedge clk);
        check(0);
        reset = 0;
        for (i=1; i<=38; i=i+1) begin
            tick = 1;
            @(negedge clk);
            check(i%15);
            tick = 0;
            @(negedge clk);
            check(i%15);
        end
        reset = 1;
        tick = 1;
        @(negedge clk);
        check(0);
        if (!errors) $display("PASS traffic_fsm_tb");
        $finish;
    end
endmodule
