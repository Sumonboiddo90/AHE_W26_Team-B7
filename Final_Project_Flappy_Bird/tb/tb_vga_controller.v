`timescale 1ns/1ps
module tb_vga_controller;
    reg clk=0, reset=1;
    always #5 clk=~clk;
    wire [9:0] x,y;
    wire ce,active,hs,vs,frame;
    wire [11:0] rgb;
    vga_controller dut(clk,reset,x,y,ce,active,hs,vs,frame);
    color_bars bars(x,active,rgb);
    integer i,j,p;
    initial begin
        @(negedge clk); reset=0;
        for(j=0;j<525;j=j+1)
            for(i=0;i<800;i=i+1)
                for(p=0;p<4;p=p+1) begin
                    if(x!==i || y!==j || ce!==(p==3) ||
                       active!==(i<640 && j<480) ||
                       hs!==(i<656 || i>=752) || vs!==(j<490 || j>=492) ||
                       frame!==(i==799 && j==524 && p==3))
                        $fatal(1,"timing at %d %d %d",i,j,p);
                    if(!active && rgb!==0) $fatal(1,"blanking");
                    if(active && i==0 && rgb!==12'hfff) $fatal(1,"white");
                    @(negedge clk);
                end
        if(x!==0 || y!==0 || frame!==0) $fatal(1,"wrap");
        $display("PASS VGA 800x525, 4 clocks/pixel, active 640x480, sync, blanking, wrap");
        $finish;
    end
endmodule
