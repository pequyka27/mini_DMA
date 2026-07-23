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
        string test_name;
        dma_seq_random_basic seq_basic;
        dma_seq_random_rstn  seq_rstn;
        dma_seq_direct_len   seq_len;
        dma_seq_master       seq_mst;

        if (seq_h== null) begin
            if ($value$plusargs("TESTNAME=%s", test_name)) begin
                case (test_name)
                    "basic":      begin seq_basic= new(gen_drv, num); seq_h= seq_basic; end
                    "rstn":       begin seq_rstn= new(gen_drv, num); seq_h= seq_rstn;  end
                    "direct_len": begin seq_len= new(gen_drv, num); seq_h= seq_len;   end
                    default:      begin seq_mst= new(gen_drv, num); seq_h= seq_mst;   end
                endcase
            end else begin
                seq_mst= new(gen_drv, num);
                seq_h= seq_mst;
            end
        end

        fork
            seq_h.run();
            dma_drv_h.run();
            dma_ram_drv_h.run();
            dma_mon_h.run();
            dma_sb_h.run();
        join_any

        wait(gen_drv.num()== 0);
        wait(mon_sb.num()==0);

        #100 $display("===TEST FINISH===");
        dma_sb_h.report();
    endtask //automatic
endclass //dma_env