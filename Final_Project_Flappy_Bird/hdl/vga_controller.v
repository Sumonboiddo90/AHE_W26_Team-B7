`timescale 1ns/1ps
// One 100 MHz clock domain. The enable marks the last cycle of each pixel.
module vga_controller(
    input clk, reset,
    output reg [9:0] x, y,
    output pixel_ce, active, hsync, vsync, frame_tick
);
    reg [1:0] phase;
    assign pixel_ce = phase == 3;
    assign active = x < 640 && y < 480;
    assign hsync = !(x >= 656 && x < 752);
    assign vsync = !(y >= 490 && y < 492);
    assign frame_tick = pixel_ce && x == 799 && y == 524;
    always @(posedge clk) begin
        if (reset) begin
            phase <= 0;
            x <= 0;
            y <= 0;
        end else begin
            phase <= phase + 1'b1;
            if (pixel_ce) begin
                if (x == 799) begin
                    x <= 0;
                    y <= y == 524 ? 0 : y + 1'b1;
                end else x <= x + 1'b1;
            end
        end
    end
endmodule

module color_bars(input [9:0] x, input active, output [11:0] rgb);
    wire [2:0] color = x<80 ? 7 : x<160 ? 6 : x<240 ? 3 : x<320 ? 2 :
                       x<400 ? 5 : x<480 ? 4 : x<560 ? 1 : 0;
    assign rgb = active ? {{4{color[2]}},{4{color[1]}},{4{color[0]}}} : 12'h000;
endmodule
