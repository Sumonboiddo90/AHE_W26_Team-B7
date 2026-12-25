module team_top(input CLK100MHZ,BTNC,BTNU,BTND,SW0,M_DATA,CPU_RESETN,
 output [3:0] VGA_R,VGA_G,VGA_B, output VGA_HS,VGA_VS,M_CLK,M_LRSEL);
 wire [31:0] command,status;
 wire [15:0] control,pcm;
 wire [9:0] addr;
 wire reset,ack,ready,overrun;
 assign status={13'b0,control[0],overrun,ready,pcm};
 processor cpu(.clk(CLK100MHZ),.resetn(CPU_RESETN),.command(command),.status(status));
 control_register regs(CLK100MHZ,reset,SW0,command,control,addr,ack);
 audio_frontend audio(.clk(CLK100MHZ),.rst(reset),.M_DATA(M_DATA),.rd_addr(addr),
   .ack(ack),.M_CLK(M_CLK),.M_LRSEL(M_LRSEL),.ready(ready),.overrun(overrun),.rd_data(pcm));
 game_display display(.CLK100MHZ(CLK100MHZ),.BTNC(BTNC),.BTNU(BTNU),.BTND(BTND),
   .VGA_R(VGA_R),.VGA_G(VGA_G),.VGA_B(VGA_B),.VGA_HS(VGA_HS),.VGA_VS(VGA_VS),
   .control(control),.reset(reset));
endmodule
