`timescale 1ns/1ps
module main_tb;
    reg clk = 0, reset = 0;
    integer i, errors;
    always #10 clk = ~clk;
    wire [6:0] h5,h4,h3,h2,h1,h0;
    main #(.N(4), .M(4'd2)) dut(clk,reset,h5,h4,h3,h2,h1,h0);

    task check;
        input integer sec;
        reg [41:0] expected;
        begin
            case (sec)
                -1: expected = {7'h77,7'h7f,7'h40,7'h10,7'h3f,7'h7e}; // Res
                0: expected = {7'h77,7'h7f,7'h40,7'h10,7'h3f,7'h7e};
                1: expected = {7'h77,7'h7f,7'h40,7'h00,7'h3f,7'h7e};
                2: expected = {7'h77,7'h7f,7'h40,7'h78,7'h3f,7'h7e};
                3: expected = {7'h77,7'h7f,7'h40,7'h02,7'h3f,7'h7e};
                4: expected = {7'h77,7'h7f,7'h40,7'h12,7'h3f,7'h7e};
                5: expected = {7'h77,7'h7f,7'h40,7'h19,7'h3f,7'h7e};
                6: expected = {7'h77,7'h7f,7'h40,7'h30,7'h3f,7'h3e};
                7: expected = {7'h77,7'h7f,7'h40,7'h24,7'h3f,7'h3e};
                8: expected = {7'h77,7'h7f,7'h40,7'h79,7'h0c,7'h3e};
                9: expected = {7'h7e,7'h7f,7'h40,7'h10,7'h0c,7'h77};
                10: expected = {7'h7e,7'h7f,7'h40,7'h00,7'h0c,7'h77};
                11: expected = {7'h7e,7'h7f,7'h40,7'h78,7'h0c,7'h77};
                12: expected = {7'h7e,7'h7f,7'h40,7'h02,7'h0c,7'h77};
                13: expected = {7'h7e,7'h7f,7'h40,7'h12,7'h0c,7'h77};
                14: expected = {7'h7e,7'h7f,7'h40,7'h19,7'h0c,7'h77};
                15: expected = {7'h7e,7'h7f,7'h40,7'h30,7'h3f,7'h3f};
                16: expected = {7'h7e,7'h7f,7'h40,7'h24,7'h3f,7'h3f};
                17: expected = {7'h7e,7'h7f,7'h40,7'h79,7'h3f,7'h3f};
                default: expected = 0;
            endcase
            if ({h5,h4,h3,h2,h1,h0} !== expected) begin
                errors = errors + 1;
                $display("FAIL sec=%0d expected=%h got=%h",sec,expected,{h5,h4,h3,h2,h1,h0});
            end
        end
    endtask

    initial begin
        errors = 0;
        #2 reset = 1;
        #1 check(-1);
        @(negedge dut.clk_1hz);
        reset = 0;
        for (i=0; i<47; i=i+1) begin
            @(posedge dut.clk_1hz);
            #1 check(i%18);
        end
        // Assert reset between clock edges during Green.
        #2 reset = 1;
        #1 check(-1);
        @(posedge dut.clk_1hz);
        #1 check(-1);
        @(negedge dut.clk_1hz);
        reset = 0;
        @(posedge dut.clk_1hz);
        #1 check(0);
        if (errors == 0) $display("PASS main_tb");
        $finish;
    end
endmodule
