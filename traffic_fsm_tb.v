`timescale 1ns/1ps
module traffic_fsm_tb;
    reg clk = 0, reset = 0;
    integer i, errors;
    always #10 clk = ~clk;
    wire [2:0] car;
    wire turn, walk;
    wire [3:0] remaining;
    traffic_fsm dut(clk,reset,car,turn,walk,remaining);

    task check;
        input integer sec;
        reg [14:0] expected;
        begin
            case (sec)
                -1: expected = {3'd0,3'd0,3'b100,1'b0,1'b1,4'd9}; // Res
                0: expected = {3'd1,3'd0,3'b100,1'b0,1'b1,4'd9};
                1: expected = {3'd1,3'd1,3'b100,1'b0,1'b1,4'd8};
                2: expected = {3'd1,3'd2,3'b100,1'b0,1'b1,4'd7};
                3: expected = {3'd1,3'd3,3'b100,1'b0,1'b1,4'd6};
                4: expected = {3'd1,3'd4,3'b100,1'b0,1'b1,4'd5};
                5: expected = {3'd1,3'd5,3'b100,1'b0,1'b1,4'd4};
                6: expected = {3'd2,3'd0,3'b110,1'b0,1'b1,4'd3};
                7: expected = {3'd2,3'd1,3'b110,1'b0,1'b1,4'd2};
                8: expected = {3'd3,3'd0,3'b110,1'b1,1'b1,4'd1};
                9: expected = {3'd4,3'd0,3'b001,1'b1,1'b0,4'd9};
                10: expected = {3'd4,3'd1,3'b001,1'b1,1'b0,4'd8};
                11: expected = {3'd4,3'd2,3'b001,1'b1,1'b0,4'd7};
                12: expected = {3'd4,3'd3,3'b001,1'b1,1'b0,4'd6};
                13: expected = {3'd4,3'd4,3'b001,1'b1,1'b0,4'd5};
                14: expected = {3'd4,3'd5,3'b001,1'b1,1'b0,4'd4};
                15: expected = {3'd5,3'd0,3'b010,1'b0,1'b0,4'd3};
                16: expected = {3'd5,3'd1,3'b010,1'b0,1'b0,4'd2};
                17: expected = {3'd5,3'd2,3'b010,1'b0,1'b0,4'd1};
                default: expected = 0;
            endcase
            if ({dut.state,dut.cnt,car,turn,walk,remaining} !== expected) begin
                errors = errors + 1;
                $display("FAIL sec=%0d expected=%h got=%h",sec,expected,{dut.state,dut.cnt,car,turn,walk,remaining});
            end
        end
    endtask

    initial begin
        errors = 0;
        #2 reset = 1;
        #1 check(-1);
        @(negedge clk);
        reset = 0;
        for (i=0; i<47; i=i+1) begin
            @(posedge clk);
            #1 check(i%18);
        end
        // Assert reset between clock edges during Green.
        #2 reset = 1;
        #1 check(-1);
        @(posedge clk);
        #1 check(-1);
        @(negedge clk);
        reset = 0;
        @(posedge clk);
        #1 check(0);
        if (errors == 0) $display("PASS traffic_fsm_tb");
        $finish;
    end
endmodule
