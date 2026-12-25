`timescale 1ns/1ps
module button_controller(input [7:0] height,input up,down,output [7:0] target);
    assign target = up==down ? height :
                    up ? (height>251 ? 8'd255 : height+8'd4) :
                         (height<4 ? 8'd0 : height-8'd4);
endmodule
