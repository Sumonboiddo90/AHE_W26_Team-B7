`timescale 1ns/1ps
// First-order synthetic PDM source. Drive each bit on the falling edge.
module tb_tone;
 reg clk=0,rst=1,data=0;
 reg [9:0] addr=0;
 wire mc,lr,ready,overrun;
 wire signed [15:0] pcm;
 audio_frontend dut(clk,rst,data,addr,1'b0,mc,lr,ready,overrun,pcm);
 always #5 clk=~clk;
 integer n=0,i,hz;
 real error=0;
 always @(negedge mc) if(!rst) begin
   error=error+0.5+0.25*$sin(6.283185307179586*n*hz/2000000.0);
   data=(error>=1);
   if(data) error=error-1;
   n=n+1;
 end
 initial begin
  if(!$value$plusargs("HZ=%d",hz)) hz=2000;
  #100; rst=0;
  wait(ready);
  for(i=0;i<1024;i=i+1) begin
    @(negedge clk); addr=i;
    @(posedge clk); #1; $display("PCM %0d",pcm);
  end
  $finish;
 end
 initial #65000000 $fatal;
endmodule
