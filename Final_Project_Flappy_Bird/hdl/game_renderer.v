`timescale 1ns/1ps
// Dusk sky, luminous gates and a folded paper glider.
module game_renderer(
    input clk,
    input [9:0] x,y,bird_y,gate_x,gap,
    input [7:0] score,
    input lost,active,
    output reg [11:0] rgb
);
    // Coordinates persist for four clocks. Two stages settle before pixel_ce.
    reg [9:0] dx, dy;
    reg glider, upper;
    wire [2:0] edge_dist=dy[2:0] ^ {3{dy[3]}};
    wire [4:0] limit=edge_dist*3+2;
    always @(posedge clk) begin
        dx <= x-108;
        dy <= y-bird_y;
        glider <= dx<24 && dy<16 && dx[4:0]<=limit;
        upper <= dy<8;
    end

    wire [2:0] digit=~x[6:4];
    always @* begin
        rgb=y<120 ? 12'h125 : y<240 ? 12'h236 : y<360 ? 12'h347 : 12'h558;
        if(x[6:0]=={y[4:0],2'b11} && y[5:0]==30) rgb=12'hadc;
        if(x>=gate_x && x<gate_x+44 && (y<gap || y>=gap+144)) begin
            rgb=x<gate_x+6 ? 12'h6ee : x>=gate_x+38 ? 12'h176 : 12'h299;
            if(y+8>=gap && y<gap+152) rgb=12'hbfc;
        end
        if(glider)
            rgb=upper ? 12'hfff : 12'hfa4;
        // Eight binary lamps, MSB at left.
        if(y>=8 && y<18 && x<128 && x[3:0]>=4)
            rgb=score[digit] ? 12'hfd6 : 12'h012;
        if(lost && (x<6 || y<6 || x>=634 || y>=474)) rgb=12'hf35;
        if(!active) rgb=0;
    end
endmodule
