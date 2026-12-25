// 3-stage CIC, R=125, M=1. Integrators deliberately wrap modulo 2^24.
// Stagger the comb stages across system clocks to shorten carry chains.
module pdm_filter(input clk, rst, pdm_bit, bit_valid,
    output reg signed [15:0] pcm, output reg sample_valid);
    reg signed [23:0] a,b,c,z1,z2,z3,d1,d2;
    reg [6:0] count;
    reg [2:0] valid;
    wire signed [23:0] d3 = d2 - z3;
    wire signed [23:0] scaled = d3 >>> 6;
    always @(posedge clk) begin
        if (rst) begin
            a<=0; b<=0; c<=0; z1<=0; z2<=0; z3<=0;
            count<=0; d1<=0; d2<=0; valid<=0; pcm<=0; sample_valid<=0;
        end else begin
            valid <= {valid[1:0], bit_valid && count==124};
            sample_valid <= valid[2];
            if (bit_valid) begin
                a <= a + (pdm_bit ? 24'sd1 : -24'sd1);
                b <= b + a;
                c <= c + b;
                count <= count==124 ? 0 : count+1'b1;
            end
            if (valid[0]) begin
                d1 <= c-z1;
                z1 <= c;
            end
            if (valid[1]) begin
                d2 <= d1-z2;
                z2 <= d1;
            end
            if (valid[2]) begin
                z3 <= d2;
                if (scaled > 32767) pcm <= 16'sh7fff;
                else if (scaled < -32768) pcm <= 16'sh8000;
                else pcm <= scaled[15:0];
            end
        end
    end
endmodule
