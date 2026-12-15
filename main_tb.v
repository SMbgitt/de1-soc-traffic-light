`timescale 1ns/1ps
module main_tb;
    reg clk = 0, reset = 1;
    wire [6:0] h5,h4,h3,h2,h1,h0;
    main #(.N(4), .M(4'd2)) dut(clk,reset,h5,h4,h3,h2,h1,h0);
    always #5 clk = ~clk;
    integer i, errors;
    reg [41:0] expected;

    task check;
        input integer sec;
        begin
            case (sec)
                0: expected = {7'h02, 7'h02, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                1: expected = {7'h02, 7'h12, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                2: expected = {7'h02, 7'h19, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                3: expected = {7'h02, 7'h30, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                4: expected = {7'h02, 7'h24, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                5: expected = {7'h02, 7'h79, 7'h7f, 7'h2f, 7'h7f, 7'h7f};
                6: expected = {7'h2f, 7'h10, 7'h7f, 7'h2f, 7'h11, 7'h7f};
                7: expected = {7'h2f, 7'h00, 7'h7f, 7'h2f, 7'h11, 7'h7f};
                8: expected = {7'h2f, 7'h78, 7'h7f, 7'h2f, 7'h11, 7'h0c};
                9: expected = {7'h2f, 7'h02, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                10: expected = {7'h2f, 7'h12, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                11: expected = {7'h2f, 7'h19, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                12: expected = {7'h2f, 7'h30, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                13: expected = {7'h2f, 7'h24, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                14: expected = {7'h2f, 7'h79, 7'h7f, 7'h02, 7'h7f, 7'h0c};
                default: expected = 0;
            endcase
            if ({h5,h4,h3,h2,h1,h0} !== expected) begin
                errors = errors + 1;
                $display("FAIL t=%t sec=%0d expected=%h got=%h", $time, sec,
                         expected, {h5,h4,h3,h2,h1,h0});
            end
        end
    endtask

    initial begin
        errors = 0;
        @(negedge clk);
        check(0);
        reset = 0;
        for (i=1; i<=154; i=i+1) begin
            @(negedge clk);
            check((i/4)%15);
        end
        reset = 1;
        @(negedge clk);
        check(0);
        reset = 0;
        for (i=1; i<=4; i=i+1) begin
            @(negedge clk);
            check(i/4);
        end
        if (errors == 0) $display("PASS");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule

