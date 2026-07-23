class dma_env;
    virtual dma_if.DRIVER dma_if_drv_h;
    virtual dma_if.RAM_DRIVER dma_if_mem_drv_h;
    virtual dma_if.MONITOR dma_if_mon_h;

    mailbox #(dma_tx) gen_drv;
    mailbox #(dma_tx) mon_sb;

    dma_ram dma_ram_h;

    dma_seq dma_seq_h;
    dma_drv dma_drv_h;
    dma_ram_drv dma_ram_drv_h;
    dma_mon dma_mon_h;
    dma_sb dma_sb_h;

    int num;
    int seed;

    function new(virtual dma_if.DRIVER dma_if_drv_h, virtual dma_if.RAM_DRIVER dma_if_mem_drv_h, virtual dma_if.MONITOR dma_if_mon_h, dma_ram dma_ram_h, int num, int seed);
        this.dma_if_drv_h= dma_if_drv_h;
        this.dma_if_mem_drv_h= dma_if_mem_drv_h;
        this.dma_if_mon_h= dma_if_mon_h;

        gen_drv= new();
        mon_sb= new();

        this.dma_ram_h= dma_ram_h;

        dma_drv_h= new(gen_drv, dma_if_drv_h);
        dma_ram_drv_h= new(dma_if_mem_drv_h, dma_ram_h);
        dma_mon_h= new(mon_sb, dma_if_mon_h);
        dma_sb_h= new(mon_sb, dma_ram_h);

        this.num=num;
        this.seed= seed;
    endfunction //new()

    task automatic run(dma_seq seq_h= null);
        if (seq_h== null) begin
            dma_seq_random_basic default_seq= new(gen_drv, num);
            seq_h= default_seq;
        end
        fork
            seq_h.run();
            dma_drv_h.run();
            dma_ram_drv_h.run();
            dma_mon_h.run();
            dma_sb_h.run();
        join_any

        wait(gen_drv.num()==0);
        wait(mon_sb.num()==0);

        #100 $display("===TEST FINISH===");
        dma_sb_h.report();
    endtask //automatic
endclass //dma_env