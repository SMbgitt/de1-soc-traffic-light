`timescale 1ns/1ps
module coder_light_tb;
    reg [1:0] data;
    wire [27:0] result;
    reg [27:0] expected [0:3];
    integer i, errors;
    coder_light dut(data,result[27:21],result[20:14],result[13:7],result[6:0]);
    initial begin
        errors = 0;
        expected[0] = {7'h02, 7'h2f, 7'h7f, 7'h7f};
        expected[1] = {7'h2f, 7'h2f, 7'h11, 7'h7f};
        expected[2] = {7'h2f, 7'h2f, 7'h11, 7'h0c};
        expected[3] = {7'h2f, 7'h02, 7'h7f, 7'h0c};
        for (i=0; i<4; i=i+1) begin
            data = i[1:0];
            #200;
            if (result !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL input=%d expected=%h got=%h",data,expected[i],result);
            end
        end
        if (!errors) $display("PASS coder_light_tb");
        $finish;
    end
endmodule
