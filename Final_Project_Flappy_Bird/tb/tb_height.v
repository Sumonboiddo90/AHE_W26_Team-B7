`timescale 1ns/1ps
// Verify every control code, including both endpoints and the reset position.
module tb_height;
    reg clk=0, reset=1;
    reg [15:0] control=1;
    wire [9:0] y,x,gap;
    wire [7:0] score;
    wire lost;
    integer h,expected;
    always #5 clk=~clk;
    game_logic dut(clk,reset,1'b1,1'b0,1'b0,control,y,x,gap,score,lost);
    initial begin
        for(h=0; h<256; h=h+1) begin
            // Restart before the gate arrives.
            if(h%64==0) begin
                reset=1;
                @(negedge clk);
                if(y!==231) $fatal(1,"initial y");
                reset=0;
            end
            control=(h<<8)|1;
            @(negedge clk);
            expected=((255-h)*464+127)/255;
            if(y!==expected || lost!==0)
                $fatal(1,"height %0d, expected %0d got %0d",h,expected,y);
        end
        $display("PASS all 256 height codes");
        $finish;
    end
endmodule
