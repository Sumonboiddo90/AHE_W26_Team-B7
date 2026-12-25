module audio_frontend(input clk,rst,M_DATA, input [9:0] rd_addr, input ack,
    output M_CLK,M_LRSEL,ready,overrun, output signed [15:0] rd_data);
    wire pdm_bit,bit_valid,sample_valid;
    wire signed [15:0] pcm;
    pdm_capture capture(clk,rst,M_DATA,M_CLK,M_LRSEL,pdm_bit,bit_valid);
    pdm_filter filter(clk,rst,pdm_bit,bit_valid,pcm,sample_valid);
    sample_buffer buffer_mem(clk,rst,pcm,sample_valid,rd_addr,ack,ready,overrun,rd_data);
endmodule
