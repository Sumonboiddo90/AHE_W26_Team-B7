`timescale 1ns/1ps
module tb_sample_buffer;
    reg clk=0,rst=1,v=0,ack=0;
    reg signed [15:0] pcm;
    reg [9:0] addr=0;
    wire ready,overrun;
    wire signed [15:0] data;
    sample_buffer dut(clk,rst,pcm,v,addr,ack,ready,overrun,data);
    always #5 clk=~clk;
    integer i,j;
    initial begin
        repeat (2) @(negedge clk);
        rst=0;
        for (j=0;j<2;j=j+1) begin
            v=1;
            for (i=0;i<1024;i=i+1) begin
                pcm=i-512+j;
                @(negedge clk);
                if (ready!==(i==1023)) $fatal(1,"ready");
            end
            pcm=-3000;
            @(negedge clk);
            if (overrun!==1) $fatal(1,"lost sample");
            v=0;
            for (i=0;i<1024;i=i+1) begin
                addr=i;
                @(negedge clk);
                if (data!==(i-512+j)) $fatal(1,"read %d %d",i,data);
            end
            ack=1; v=1;
            repeat (5) @(negedge clk);
            if (ready!==0) $fatal(1,"release");
            ack=0;
        end
        rst=1; @(negedge clk);
        if (overrun!==0) $fatal(1,"reset");
        $display("PASS sample_buffer"); $finish;
    end
endmodule
