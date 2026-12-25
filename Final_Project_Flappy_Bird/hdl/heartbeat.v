module heartbeat(input CLK100MHZ,output LED0);
 reg [26:0] count=0;
 always @(posedge CLK100MHZ) count<=count+1;
 assign LED0=count[26];
endmodule
