`timescale 1ns/1ps
// Player occupies [108,132) and [bird_y,bird_y+16).
// Gate occupies [gate_x,gate_x+44), opening [gap,gap+144).
module game_logic(
    input clk,reset,tick,up,down,
    input [15:0] control,
    output reg [9:0] bird_y,
    output reg [9:0] gate_x,gap,
    output reg [7:0] score,
    output reg lost
);
    reg [7:0] height;
    wire [7:0] target;
    button_controller buttons(height,up,down,target);
    wire [7:0] next_height = control[0] ? control[15:8] : target;
    // 256 constant entries. Division happens when building the ROM.
    // Register the exact same coordinate used by the collision check.
    reg [9:0] y_of_height [0:255];
    integer i, position;
    initial begin
        for(i=0; i<256; i=i+1) begin
            position=464-(i*464+127)/255;
            y_of_height[i]=position[9:0];
        end
    end
    wire [9:0] ny=y_of_height[next_height];
    wire [9:0] nx=gate_x==0 ? 640 : gate_x-4;
    wire hit=nx<132 && nx+44>108 && (ny<gap || ny+16>gap+144);
    always @(posedge clk) begin
        if(reset) begin
            height<=128;
            bird_y<=464-(128*464+127)/255;
            gate_x<=640;
            gap<=168;
            score<=0;
            lost<=0;
        end else if(tick && !lost) begin
            height<=next_height;
            bird_y<=ny;
            gate_x<=nx;
            lost<=hit;
            if(nx==64 && score!=255) score<=score+1'b1;
            if(gate_x==0)
                case(gap)
                    168: gap<=64;
                    64: gap<=272;
                    default: gap<=168;
                endcase
        end
    end
endmodule
