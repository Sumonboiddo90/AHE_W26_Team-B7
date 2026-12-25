`timescale 1ns/1ps
module tb_pdm_capture;
    reg clk=0,rst=1,data=0;
    wire m,lr,p,v;
    pdm_capture dut(clk,rst,data,m,lr,p,v);
    always #5 clk=~clk;
    integer i;
    initial begin
        repeat (2) @(negedge clk);
        rst=0;
        for (i=1;i<=1000;i=i+1) begin
            @(negedge clk);
            if (m!==((i/25)%2) || lr!==0 || v!==(i%50==25)) $fatal(1,"clock %d",i);
            if (v && p!==data) $fatal(1,"bit");
            if (i%50==0) data=~data;
        end
        $display("PASS pdm_capture"); $finish;
    end
endmodule
