`timescale 1ns/1ps
module light_symbol
(
    input  wire [3:0] data,
    output wire [6:0] seg
);

    reg [6:0] code;
    assign seg = code;

    always @(*)
    begin
        case (data)
            4'd0:    code = 7'b1111111; // _
            4'd1:    code = 7'b0101111; // r
            4'd2:    code = 7'b0010001; // Y
            4'd3:    code = 7'b0000010; // G
            4'd4:    code = 7'b0001100; // P
            default: code = 7'b1111111; // _
        endcase
    end

endmodule

module coder_light(
    input wire [1:0] state,
    output wire [6:0] hex5, hex2, hex1, hex0
);
    localparam OFF=4'd0, R=4'd1, Y=4'd2, G=4'd3, P=4'd4;
    light_symbol dec5 (.data(state == 0 ? G : R), .seg(hex5));
    light_symbol dec2 (.data(state == 3 ? G : R), .seg(hex2));
    light_symbol dec1 (.data(state == 1 || state == 2 ? Y : OFF), .seg(hex1));
    light_symbol dec0 (.data(state[1] ? P : OFF), .seg(hex0));
endmodule