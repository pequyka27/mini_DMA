interface dma_if (input clk, rstn);
    logic start;
    logic[31:0] src_addr, dst_addr;
    shortint len;
    logic[31:0] rd_data;

    logic busy, done, error;
    logic[31:0] rd_addr, wt_addr;
    logic rd_en, wt_en;
    logic[31:0] wt_data;

    modport DRIVER (
        input clk, rstn, busy, done, error, wt_en, rd_en, rd_addr, wt_addr, wt_data,
        output start, src_addr, dst_addr, len, rd_data
    );

    modport MONITOR (
        input clk, rstn,
        input busy, done, error, wt_en, rd_en, rd_addr, wt_addr, wt_data,
        input start, src_addr, dst_addr, len, rd_data
    );

    modport RAM_DRIVER (
        input clk, rstn, busy, done, error, wt_en, rd_en, rd_addr, wt_addr, wt_data, start, src_addr, dst_addr, len, 
        output rd_data
    );

    clocking cb @(posedge clk);
        default input #1ns output #1ns;

        output start, src_addr, dst_addr, len, rd_data;
        input busy, done, error, rd_addr, wt_addr, rd_en, wt_en, wt_data;
    endclocking
    
endinterface //dma_if