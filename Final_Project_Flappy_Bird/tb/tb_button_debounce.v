`timescale 1ns/1ps
module tb_button_debounce;
    reg clk=0,raw=0;
    always #5 clk=~clk;
    wire clean;
    button_debounce #(.CYCLES(4)) dut(clk,raw,clean);
    initial begin
        @(negedge clk); raw=1;
        repeat(3) @(negedge clk); raw=0;
        repeat(3) @(negedge clk); raw=1;
        repeat(5) begin
            @(negedge clk);
            if(clean!==0) $fatal(1,"bounce");
        end
        @(negedge clk);
        if(clean!==1) $fatal(1,"press");
        raw=0;
        repeat(6) @(negedge clk);
        if(clean!==0) $fatal(1,"release");
        $display("PASS debounce");
        $finish;
    end
endmodule
