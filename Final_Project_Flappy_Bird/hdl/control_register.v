// GPIO channel 1 is a transport word. Only the low 16 bits are game control.
// SW0 is authoritative. Firmware never drives the physical mode switch.
module control_register(input clk, reset, SW0, input [31:0] command,
 output [15:0] control, output [9:0] rd_addr, output ack);
 (* ASYNC_REG="TRUE" *) reg [1:0] mode=0;
 reg [7:0] height=128;
 always @(posedge clk) begin
   mode <= {mode[0],SW0};
   if(reset) height <= 128;
   else if(command[27]) height <= command[15:8];
 end
 assign control={height,7'b0,mode[1]};
 assign rd_addr=command[25:16];
 assign ack=command[26];
endmodule
