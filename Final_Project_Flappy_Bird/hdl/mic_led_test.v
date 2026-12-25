// Bar graph of peak density deviation over 2048 windows of 128 bits.
module mic_led_test #(parameter WINDOWS=2048)(input CLK100MHZ,BTNC,M_DATA, output M_CLK,M_LRSEL,
    output reg [3:0] LED);
    (* ASYNC_REG="TRUE" *) reg [1:0] reset_sync=3;
    always @(posedge CLK100MHZ) reset_sync <= {reset_sync[0],BTNC};
    wire rst = reset_sync[1];
    wire bit_valid,pdm_bit;
    pdm_capture capture(CLK100MHZ,rst,M_DATA,M_CLK,M_LRSEL,pdm_bit,bit_valid);
    reg [6:0] index;
    reg [7:0] ones, peak;
    reg [10:0] windows;
    wire [7:0] total = ones + pdm_bit;
    wire [7:0] delta = total>=64 ? total-64 : 64-total;
    wire [7:0] maximum = delta>peak ? delta : peak;
    always @(posedge CLK100MHZ) begin
        if (rst) begin
            index<=0; ones<=0; peak<=0; windows<=0; LED<=0;
        end else if (bit_valid) begin
            index<=index+1'b1;
            if (index==127) begin
                ones<=0;
                windows<=windows+1'b1;
                if (windows==WINDOWS-1) begin
                    windows<=0;
                    LED<={maximum>=16,maximum>=8,maximum>=4,maximum>=2};
                    peak<=0;
                end else peak<=maximum;
            end else ones<=total;
        end
    end
endmodule
