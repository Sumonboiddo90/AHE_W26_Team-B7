// Isolate the board inputs before testing VGA or MicroBlaze.
module controls_test #(parameter CYCLES=500000) (
    input CLK100MHZ,BTNU,BTND,BTNC,SW0,
    output [3:0] LED
);
    wire [15:0] control;
    button_debounce #(.CYCLES(CYCLES)) up(CLK100MHZ,BTNU,LED[0]);
    button_debounce #(.CYCLES(CYCLES)) down(CLK100MHZ,BTND,LED[1]);
    button_debounce #(.CYCLES(CYCLES)) center(CLK100MHZ,BTNC,LED[2]);
    control_register regs(.clk(CLK100MHZ),.reset(LED[2]),.SW0(SW0),
                          .command(32'b0),.control(control),.rd_addr(),.ack());
    assign LED[3]=control[0];
endmodule
