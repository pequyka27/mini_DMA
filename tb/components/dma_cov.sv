class dma_cov;
    mailbox #(dma_tx) mon_cov;
    dma_tx item;

    covergroup dma_cg;
        cp_len:     coverpoint item.len { bins b_zero  = {0};
                                          bins b_one   = {1};
                                          bins b_short = {[2:16]};
                                          bins b_med   = {[17:127]};
                                          bins b_max   = {128};}

        cp_error:   coverpoint item.error { bins b_okay  = {1'b0};
                                            bins b_error = {1'b1};}

        cp_src:     coverpoint item.src_addr { bins b_min  = {32'h0000_0000};
                                               bins b_low  = {[32'h0000_0001:32'h0000_01FF]};
                                               bins b_high = {[32'h0000_0200:$]};}

        cp_overlap: coverpoint ((item.src_addr == item.dst_addr) ||
                                ((item.src_addr < (item.dst_addr + item.len*4)) &&
                                 (item.dst_addr < (item.src_addr + item.len*4)))) {
                                            bins b_disjoint = {1'b0};
                                            bins b_overlap  = {1'b1};}

        cx_len_err: cross cp_len, cp_error { ignore_bins ig_zero_ok  = binsof(cp_len.b_zero) && binsof(cp_error.b_okay);
                                             ignore_bins ig_norm_err = !binsof(cp_len.b_zero) && binsof(cp_error.b_error);}
    endgroup

    function new(mailbox #(dma_tx) mon_cov);
        this.mon_cov = mon_cov;
        dma_cg = new();
    endfunction

    task automatic run();
        forever begin
            mon_cov.get(item);
            if (item.start)
                dma_cg.sample();
        end
    endtask

    function void report();
        $display("  DMA FUNCTIONAL COVERAGE : %0.2f%%", dma_cg.get_inst_coverage());
    endfunction
endclass
