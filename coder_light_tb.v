`timescale 1ns/1ps
module coder_light_tb;
    reg [2:0] car;
    reg turn, walk;
    wire [6:0] hex5, hex1, hex0;
    integer errors;
    coder_light dut(car,turn,walk,hex5,hex1,hex0);
    task check;
        input [2:0] lamps;
        input arrow, pedestrian;
        input [6:0] ped_seg, turn_seg, car_seg;
        begin
            car = lamps;
            turn = arrow;
            walk = pedestrian;
            #100;
            if ({hex5,hex1,hex0} !== {ped_seg,turn_seg,car_seg}) begin
                errors = errors + 1;
                $display("FAIL car=%b turn=%b walk=%b",car,turn,walk);
            end
        end
    endtask
    initial begin
        errors = 0;
        check(3'b100,0,1,7'h77,7'h3f,7'h7e);
        check(3'b110,0,1,7'h77,7'h3f,7'h3e);
        check(3'b110,1,1,7'h77,7'h0c,7'h3e);
        check(3'b001,1,0,7'h7e,7'h0c,7'h77);
        check(3'b010,0,0,7'h7e,7'h3f,7'h3f);
        if (!errors) $display("PASS coder_light_tb");
        $finish;
    end
endmodule
