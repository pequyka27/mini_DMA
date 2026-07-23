class dma_tx;
    rand logic rstn;
    rand shortint len;
    rand logic[31:0] src_addr, dst_addr;
    rand logic[31:0] rd_data;

    logic busy, done, error;
    logic[31:0] rd_addr, wt_addr;
    logic rd_en, wt_en;
    logic[31:0] wt_data;

    constraint rstn_rate {
        rstn dist {1:/990, 0:/10};
    }
    constraint addr_limit {
        src_addr inside {[32'h0:32'hFF9]};
        dst_addr inside {[32'h0:32'hFF9]};
    }
endclass //dma_tx
