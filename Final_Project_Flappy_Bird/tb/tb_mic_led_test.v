`timescale 1ns/1ps
module tb_mic_led_test;
    reg clk=0,btn=1,data=0;
    wire m,lr;
    wire [3:0] leds;
    mic_led_test #(.WINDOWS(2)) dut(clk,btn,data,m,lr,leds);
    always #5 clk=~clk;
    initial begin
        #400000; $fatal(1,"timeout");
    end
    initial begin
        repeat (5) @(negedge clk);
        btn=0;
        repeat (256) begin
            @(negedge m); data=~data;
        end
        if (leds!==0) $fatal(1,"quiet");
        data=1;
        repeat (256) @(negedge m);
        if (leds!==15) $fatal(1,"maximum");
        $display("PASS mic_led_test"); $finish;
    end
endmodule
