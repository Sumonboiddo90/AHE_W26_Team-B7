// Wrap the production top. Only the vendor processor is replaced.
// Drive its GPIO with the same C polling loop that is used on the board.
module processor(input clk, resetn, output [31:0] command,input [31:0] status);
    assign command=system_model.command;
endmodule
module system_model(
    input clk,sw,up,down,center,pdm,
    input [31:0] command,
    output [31:0] status,
    output [11:0] rgb,
    output mic_clk,ce,tick,lost,
    output [9:0] x,y,bird,
    output [7:0] score
);
    wire hs,vs,lr;
    team_top dut(clk,center,up,down,sw,pdm,1'b1,
                 rgb[11:8],rgb[7:4],rgb[3:0],hs,vs,mic_clk,lr);
    assign status=dut.status;
    assign ce=dut.display.ce;
    assign tick=dut.display.tick;
    assign x=dut.display.x;
    assign y=dut.display.y;
    assign bird=dut.display.bird_y;
    assign score=dut.display.score;
    assign lost=dut.display.lost;
endmodule
