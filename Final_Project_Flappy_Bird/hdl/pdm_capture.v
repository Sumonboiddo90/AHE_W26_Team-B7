// Digilent Nexys A7 manual 14.2: LRSEL=0 reads on the rising edge.
// Only clk drives logic. The outgoing clock rises after the sampling flop.
module pdm_capture(input clk, rst, M_DATA,
    output reg M_CLK, output M_LRSEL, output reg pdm_bit, bit_valid);
    reg [4:0] divider;
    assign M_LRSEL = 1'b0;
    always @(posedge clk) begin
        bit_valid <= 0;
        if (rst) begin
            M_CLK <= 0;
            divider <= 0;
            pdm_bit <= 0;
        end else if (divider == 24) begin
            divider <= 0;
            M_CLK <= ~M_CLK;
            if (!M_CLK) begin
                pdm_bit <= M_DATA;
                bit_valid <= 1;
            end
        end else divider <= divider + 1'b1;
    end
endmodule
