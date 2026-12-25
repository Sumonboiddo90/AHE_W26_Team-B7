`timescale 1ns/1ps
module button_debounce #(parameter CYCLES=500000)(
    input clk, raw, output reg clean=0
);
    (* ASYNC_REG="TRUE" *) reg [1:0] sync=0;
    reg [$clog2(CYCLES+1)-1:0] count=0;
    always @(posedge clk) begin
        sync <= {sync[0],raw};
        if(sync[1]==clean) count<=0;
        else if(count==CYCLES-1) begin
            clean<=sync[1];
            count<=0;
        end else count<=count+1'b1;
    end
endmodule
