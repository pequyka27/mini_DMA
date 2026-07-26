class dma_drv;
    mailbox #(dma_tx) gen_drv;
    virtual dma_if.DRIVER dma_if_h;
    dma_tx item;

    function new(mailbox #(dma_tx) gen_drv, virtual dma_if.DRIVER dma_if_h);
        this.gen_drv = gen_drv;
        this.dma_if_h = dma_if_h;
    endfunction //new()

    task automatic run();
        dma_if_h.start <= 0;
        forever begin
            gen_drv.get(item); 
            wait(dma_if_h.busy == 0);
            @(posedge dma_if_h.clk);

            dma_if_h.src_addr<= item.src_addr;
            dma_if_h.dst_addr<= item.dst_addr;
            dma_if_h.len<= item.len;
            dma_if_h.start<= 1;

            @(posedge dma_if_h.clk);
            if (dma_if_h.error) begin
                dma_if_h.start<= 0;
            end else begin
                dma_if_h.start<= 0;
                wait(dma_if_h.done== 1);
            end
        end
    endtask //automatic

endclass //dma_drv