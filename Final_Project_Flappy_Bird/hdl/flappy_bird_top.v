`timescale 1ns/1ps
module flappy_bird_top #(parameter PATTERN=0)(
    input CLK100MHZ,BTNC,BTNU,BTND,
    output [3:0] VGA_R,VGA_G,VGA_B,
    output VGA_HS,VGA_VS
);
    wire reset;
    game_display #(.PATTERN(PATTERN)) display(CLK100MHZ,BTNC,BTNU,BTND,
        VGA_R,VGA_G,VGA_B,VGA_HS,VGA_VS,16'b0,reset);
endmodule

module game_display #(parameter PATTERN=0)(
    input CLK100MHZ,BTNC,BTNU,BTND,
    output reg [3:0] VGA_R,VGA_G,VGA_B,
    output reg VGA_HS,VGA_VS,
    input [15:0] control,
    output reset
);
    wire clk=CLK100MHZ;
    reg startup=1;
    always @(posedge clk) startup<=0;
    wire center,up,down;
    button_debounce c(clk,BTNC,center), u(clk,BTNU,up), d(clk,BTND,down);
    assign reset=startup || center;

    wire [9:0] x,y,bird_y,gate_x,gap;
    wire [7:0] score;
    wire [11:0] bars,scene;
    wire ce,active,hs,vs,tick,lost;
    // Restart leaves monitor sync running.
    vga_controller scan(clk,startup,x,y,ce,active,hs,vs,tick);
    color_bars pattern(x,active,bars);
    game_logic play(clk,reset,tick,up,down,control,bird_y,gate_x,gap,score,lost);
    game_renderer render(clk,x,y,bird_y,gate_x,gap,score,lost,active,scene);
    always @(posedge clk) begin
        if(startup) begin
            {VGA_R,VGA_G,VGA_B}<=0;
            {VGA_HS,VGA_VS}<=2'b11;
        end else if(ce) begin
            {VGA_R,VGA_G,VGA_B}<=PATTERN ? bars : scene;
            {VGA_HS,VGA_VS}<={hs,vs};
        end
    end
endmodule
