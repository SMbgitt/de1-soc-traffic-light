`timescale 1ns / 100ps

module main_tb;
    localparam N = 4;
    localparam M = 4'd2;
    localparam T = 20;
    reg clk;
    reg reset;
    wire [6:0] h5, h4, h3, h2, h1, h0;

    main #(.N(N), .M(M)) dut (
        .clk(clk), .reset(reset),
        .hex5(h5), .hex4(h4), .hex3(h3),
        .hex2(h2), .hex1(h1), .hex0(h0)
    );

    initial clk = 1'b0;
    always #(T / 2) clk = ~clk;

    initial
    begin
        reset = 1'b1;
        #(T * 10);
        @(negedge dut.clk_1hz);
        reset = 1'b0;
        repeat (47) @(posedge dut.clk_1hz);

        @(negedge dut.clk_1hz);
        reset = 1'b1;
        repeat (2) @(posedge dut.clk_1hz);
        @(negedge dut.clk_1hz);
        reset = 1'b0;
        repeat (18) @(posedge dut.clk_1hz);
        @(negedge dut.clk_1hz);
        $stop;
    end
endmodule
