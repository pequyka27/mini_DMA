class dma_ram_drv;
    virtual dma_if dma.RAM_DRIVER dma_if_h;
    dma_ram dma_ram_h;

    function new(virtual dma_if.RAM_DRIVER dma_if_h, dma_ram dma_ram_h);
        this.dma_if_h= dma_if_h;        
        this.dma_ram_h= dma_ram_h;
    endfunction //new()

    task automatic run();
        forever begin
            @(posedge dma_if_h.clk);

            if (dma_if_h.rd_en) begin
                dma_if_h.rd_data= dma_ram_h.read(dma_if_h.rd_addr);
            end
            if (dma_if_h.wt_en) begin
                dma_ram_h.write(dma_if_h.wt_addr, dma_if_h.wt_data);
            end
        end
        
    endtask //automatic
endclass //dma_ram_drv