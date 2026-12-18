class dma_mon;
    virtual dma_if.MONITOR dma_if_h;
    mailbox #(dma_tx) mon_sb;
    mailbox #(dma_tx) mon_cov;
    dma_tx dma_tx_h;


    function new(mailbox #(dma_tx) mon_sb, mailbox #(dma_tx) mon_cov, virtual dma_if dma_if_h);
        this.mon_sb= mon_sb;
        this.mon_cov= mon_cov;
        this.dma_if_h= dma_if_h;
    endfunction //new()

    task automatic run();
        forever begin
            @(posedge dma_if_h.clk);

            if (dma_if_h.start || dma_if_h.rd_en || dma_if_h.wt_en) begin
                dma_tx_h= new();

                dma_tx_h.start= dma_if_h.start;
                dma_tx_h.src_addr= dma_if_h.src_addr;
                dma_tx_h.dst_addr= dma_if_h.dst_addr;
                dma_tx_h.len= dma_if_h.len;
                dma_tx_h.rd_data= dma_if_h.rd_data;

                dma_tx_h.busy= dma_if_h.busy;
                dma_tx_h.done= dma_if_h.done;
                dma_tx_h.error= dma_if_h.error;
                dma_tx_h.rd_addr= dma_if_h.rd_addr;
                dma_tx_h.wt_addr= dma_if_h.wt_addr;
                dma_tx_h.rd_en= dma_if_h.rd_en;
                dma_tx_h.wt_en= dma_if_h.wt_en;
                dma_tx_h.wt_data= dma_if_h.wt_data;

                mon_sb.put(dma_tx_h);
                mon_cov.put(dma_tx_h);
            end
        end
    endtask //automatic
endclass //dma_mon