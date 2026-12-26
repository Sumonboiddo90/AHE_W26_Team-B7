`timescale 1ns/1ps
module lite;
bit clk=0,rst=0,av=0,wv=0,rv=0;
always #5 clk=~clk;
logic [11:0] addr;
logic [31:0] wd, words[0:9727], peaks[0:18], result;
wire ar,wr,rr,rvalid,bvalid,irq;
wire [31:0] rd;
wire [1:0] resp,bresp;
b7_fft dut(clk,rst,av,ar,addr,wv,wr,wd,4'hf,rv,rr,addr,rvalid,1'b1,rd,resp,bvalid,1'b1,bresp,irq);
task put(input [11:0] a,input [31:0] d);
begin
 @(negedge clk); addr=a; wd=d; av=1; wv=1;
 while(av||wv) begin
   @(posedge clk); av<=av&&!ar; wv<=wv&&!wr;
   @(negedge clk);
 end
 wait(bvalid); if(bresp!==0) $fatal(1,"write");
 @(posedge clk);
end endtask
task getreg(input [11:0] a);
begin
 @(negedge clk); addr=a;rv=1;
 do @(posedge clk); while(!rr);
 @(negedge clk);rv=0;
 wait(rvalid); @(posedge clk); if(resp!==0) $fatal(1,"read");result=rd;
end endtask
integer t,i,starttime;
initial begin
 $readmemh("words.hex",words); $readmemh("peaks.hex",peaks);
 repeat(20) @(negedge clk);rst=1;
 for(t=0;t<19;t=t+1) begin
  for(i=0;i<512;i=i+1) put(2048+4*i,words[512*t+i]);
  put(0,1);starttime=$time;
  // Read the sticky AXI completion flag like the MicroBlaze driver.
  // Read clears bit 1, so use the captured value without a second read.
  result=0;
  while(result[1]!==1'b1) begin
   repeat(32) @(posedge clk);
   getreg(0);
   if ($isunknown(result[1])) $fatal(1,"unknown AXI done bit");
   if (($time-starttime)>4500000) $fatal(1,"case %0d timed out, status %h",t,result);
  end
  $display("case %0d start response to AXI completion poll cycles %0d",t,($time-starttime)/10);
  getreg(16);$display("case %0d expected %0d got %0d",t,peaks[t],result);
  if(result!==peaks[t]) $fatal(1,"mismatch");
 end
 $display("PASS 19/19"); $finish;
end
initial #100000000 $fatal(1,"timeout");
endmodule
