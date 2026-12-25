`timescale 1ns/1ps
module tb_pdm_filter;
    reg clk=0,rst=1,p=0,v=0;
    wire signed [15:0] pcm;
    wire strobe;
    pdm_filter dut(clk,rst,p,v,pcm,strobe);
    always #5 clk=~clk;
    integer i,expected;
    initial begin
        repeat (2) @(negedge clk);
        rst=0;
        for (i=1;i<=7500;i=i+1) begin
            v=1;
            p=(i<=2500) ? 1 : (i<=5000 ? 0 : i%2);
            @(negedge clk);
            if (strobe!==((i%125)==3 && i>125)) $fatal(1,"strobe %d",i);
            if (strobe && (i-1)%2500>500) begin
                expected=i<=2500 ? 30517 : (i<=5000 ? -30518 : 0);
                if (^pcm===1'bx || pcm>expected+1 || pcm<expected-1)
                    $fatal(1,"pcm %d %d",i,pcm);
            end
        end
        $display("PASS pdm_filter"); $finish;
    end
endmodule
