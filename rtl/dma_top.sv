module dma_top (
    input logic clk, rstn,
    input logic start, 
    input logic[31:0] src_addr, dst_addr, 
    input shortint len,
    input logic[31:0] rd_data,

    output logic busy, done, error, 
    output logic[31:0] rd_addr, wt_addr,
    output logic rd_en, wt_en,
    output logic[31:0] wt_data
);

    
endmodule