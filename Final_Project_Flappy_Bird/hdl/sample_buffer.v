// Freeze on full. Acknowledge only after the last read.
// High ack inhibits refill, allowing slow memory-mapped software handshakes.
module sample_buffer(input clk,rst, input signed [15:0] pcm, input sample_valid,
    input [9:0] rd_addr, input ack, output reg ready, overrun,
    output reg signed [15:0] rd_data);
    (* ram_style="block" *) reg signed [15:0] mem [0:1023];
    reg [9:0] wr_addr;
    always @(posedge clk) begin
        if (!rst && !ready && !ack && sample_valid)
            mem[wr_addr] <= pcm;
        if (ready && !ack) rd_data <= mem[rd_addr];
    end
    always @(posedge clk) begin
        if (rst) begin
            ready<=0; wr_addr<=0; overrun<=0;
        end else if (ack || ready) begin
            if (ack) ready<=0;
            if (sample_valid) overrun<=1;
        end else if (sample_valid) begin
            wr_addr <= wr_addr+1'b1;
            if (wr_addr==1023) ready<=1;
        end
    end
endmodule
