`timescale 1ns/1ps
// Processor stand-in exercises the GPIO interface only.
module processor(input clk,resetn,output reg [31:0] command=0,input [31:0] status);
endmodule
module tb_team;
 reg clk=0,sw=0;
 always #5 clk=~clk;
 wire [3:0] r,g,b;
 wire hs,vs,mc,lr;
 team_top dut(clk,1'b0,1'b0,1'b0,sw,1'b0,1'b1,r,g,b,hs,vs,mc,lr);
 integer i;
 initial begin
  repeat(10) @(negedge clk);
  force dut.audio.sample_valid=1;
  for(i=0;i<1024;i=i+1) begin
   dut.audio.filter.pcm=i-512;
   @(negedge clk);
  end
  release dut.audio.sample_valid;
  release dut.audio.pcm;
  if(dut.status[16]!==1) $fatal;
  for(i=0;i<1024;i=i+1) begin
   dut.cpu.command=i<<16;
   @(negedge clk);
   if($signed(dut.status[15:0])!==i-512) $fatal;
  end
  dut.cpu.command=32'h04000000;
  @(negedge clk);
  if(dut.status[16]!==0) $fatal;
  sw=1; dut.cpu.command=32'h0800ff00;
  repeat(3) @(negedge clk);
  force dut.display.tick=1;
  @(negedge clk);
  if(dut.display.bird_y!==0) $fatal;
  $display("PASS GPIO frame read, release, mode and height");
  $finish;
 end
endmodule
