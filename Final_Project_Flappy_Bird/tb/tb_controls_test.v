`timescale 1ns/1ps
module tb_controls_test;
    reg clk=0,up=0,down=0,center=0,sw=0;
    wire [3:0] led;
    controls_test #(.CYCLES(4)) dut(clk,up,down,center,sw,led);
    always #5 clk=~clk;
    task check_led;
        input [3:0] expected;
        begin
            repeat(6) @(negedge clk);
            if(led!==expected) $fatal(1,"LED %b expected %b",led,expected);
        end
    endtask
    initial begin
        check_led(0);
        up=1; repeat(2) @(negedge clk); up=0; check_led(0);
        up=1; check_led(1);
        down=1; check_led(3);
        up=0; check_led(2);
        down=0; center=1; check_led(4);
        sw=1; check_led(12);
        center=0; check_led(8);
        sw=0; check_led(0);
        $display("PASS physical input logic: bounce, multi-press, SW0 and LED order");
        $finish;
    end
endmodule
