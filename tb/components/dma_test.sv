class dma_test;
    dma_env dma_env_h;

    function new(virtual dma_if.DRIVER dma_if_drv_h, virtual dma_if.RAM_DRIVER dma_if_mem_drv_h, virtual dma_if.MONITOR dma_if_mon_h, int num, int seed);
        dma_env_h= new(.dma_if_drv_h(dma_if_drv_h),
                       .dma_if_mem_drv_h(dma_if_mem_drv_h),
                       .dma_if_mon_h(dma_if_mon_h),
                       .seed(seed),
                       .num(num));
    endfunction //new()

    task automatic run();
        dma_seq_master master_seqs;
        dma_seq_random_basic seq_basic;
        dma_seq_random_rstn  seq_rstn;
        dma_seq_direct_len   seq_len;
        dma_seq_addr_overlap seq_overlap;
        dma_seq_addr_max seq_addr_max;
        dma_seq_addr_min seq_addr_min;
        dma_seq_b2b seq_b2b;

        master_seqs= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_len= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_basic= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_rstn= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_overlap= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_addr_max= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_addr_min= new(dma_env_h.gen_drv, dma_env_h.num);
        seq_b2b= new(dma_env_h.gen_drv, dma_env_h.num);

        master_seqs.add_seq(seq_basic);
        master_seqs.add_seq(seq_len);
        master_seqs.add_seq(seq_rstn);
        master_seqs.add_seq(seq_overlap);
        master_seqs.add_seq(seq_addr_min);
        master_seqs.add_seq(seq_addr_max);
        master_seqs.add_seq(seq_b2b);

        dma_env_h.run(master_seqs);
    endtask //automatic

endclass //dma_test