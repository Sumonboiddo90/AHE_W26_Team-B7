module tb_control_register;
 reg clk=0,rst=1,sw=0;
 reg [31:0] cmd=0;
 wire [15:0] c;
 wire [9:0] a;
 wire ack;
 control_register dut(clk,rst,sw,cmd,c,a,ack);
 always #5 clk=~clk;
 initial begin
  #10; rst=0; sw=1; cmd=32'h0fffaa01;
  #10; if(c!==16'haa00 || a!==1023 || !ack) $fatal;
  cmd=0;
  #10; if(c!==16'haa01 || ack) $fatal;
  rst=1;
  #10; if(c!==16'h8001) $fatal;
  $display("PASS control"); $finish;
 end
endmodule
