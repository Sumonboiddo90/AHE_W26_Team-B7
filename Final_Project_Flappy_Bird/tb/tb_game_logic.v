`timescale 1ns/1ps
module tb_game_logic;
    reg clk=0,reset=1,tick=1,up=0,down=0;
    reg [15:0] control=0;
    always #5 clk=~clk;
    wire [9:0] y,x,gap;
    wire [7:0] score;
    wire lost;
    game_logic dut(clk,reset,tick,up,down,control,y,x,gap,score,lost);
    task restart;
        begin
            reset=1;
            @(negedge clk);
            if(x!==640 || gap!==168 || y!==231 || lost!==0 || score!==0)
                $fatal(1,"restart");
            reset=0;
        end
    endtask
    initial begin
        restart;
        up=1; tick=0;
        repeat(5) @(negedge clk);
        if(y!==231 || x!==640) $fatal(1,"hold");
        tick=1;
        @(negedge clk);
        if(y>=231 || x!==636) $fatal(1,"movement");
        repeat(127) @(negedge clk);
        if(y!==0 || !lost || x!==128) $fatal(1,"upper collision");
        repeat(40) @(negedge clk);
        if(x!==128 || score!==0) $fatal(1,"freeze");
        restart;
        up=0; down=1;
        repeat(128) @(negedge clk);
        if(y!==464 || lost!==1) $fatal(1,"lower collision");
        restart;
        up=1;
        repeat(143) @(negedge clk);
        if(y!==231 || lost!==0 || score!==0) $fatal(1,"simultaneous");
        @(negedge clk);
        if(score!==1 || x!==64) $fatal(1,"score");
        repeat(17) @(negedge clk);
        if(score!==1 || gap!==64 || x!==640) $fatal(1,"wrap");
        control=16'hff01;
        @(negedge clk);
        if(y!==0) $fatal(1,"pitch override");
        control=16'h0001;
        @(negedge clk);
        if(y!==464) $fatal(1,"pitch low");
        $display("PASS game movement, limits, collision, freeze, restart, score, mode");
        $finish;
    end
endmodule
