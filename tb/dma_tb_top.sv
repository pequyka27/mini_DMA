`timescale 1ns/100ps

import dma_pkg::*;

module dma_tb_top ();
    logic clk, rstn;

    dma_if dma_if_h(clk, rstn);

    dma_ram dma_ram_h;
    dma_env dma_env_h;
    dma_seq_master master_seqs;
    dma_seq_random_basic seq_basic;
    dma_seq_random_rstn  seq_rstn;
    dma_seq_direct_len   seq_len;

    dma_top dut (.clk(dma_if_h.clk),
                  .rstn(dma_if_h.rstn),
                  .start(dma_if_h.start),
                  .src_addr(dma_if_h.src_addr),
                  .dst_addr(dma_if_h.dst_addr),
                  .len(dma_if_h.len),
                  .rd_data(dma_if_h.rd_data),
                  .busy(dma_if_h.busy),
                  .done(dma_if_h.done),
                  .error(dma_if_h.error),
                  .rd_addr(dma_if_h.rd_addr),
                  .wt_addr(dma_if_h.wt_addr),
                  .rd_en(dma_if_h.rd_en),
                  .wt_en(dma_if_h.wt_en),
                  .wt_data(dma_if_h.wt_data));

    initial begin
        forever begin
            #5 clk= ~clk;
        end
    end

    int num;
    int seed;
    int dummy;
    initial begin
        if (!$value$plusargs("NUM=%d", num))
            num = 10;
        if ($value$plusargs("SEED=%d", seed)) begin
            dummy = $urandom(seed);
        end else begin
            seed = 1;
        end
        $display("=== START TEST (N=%0d, SEED=%0d) ===", num, seed);
    end

    initial begin
        clk= 0;
        rstn= 0;

        repeat(2) @(posedge clk);
        rstn= 1;

        dma_ram_h= new();
        dma_env_h= new(.dma_if_drv_h(dma_if_h.DRIVER),
                       .dma_if_mem_drv_h(dma_if_h.RAM_DRIVER),
                       .dma_if_mon_h(dma_if_h.MONITOR),
                       .dma_ram_h(dma_ram_h),
                       .seed(seed),
                       .num(num));
        master_seqs= new(dma_env_h.gen_drv, num);

        seq_basic= new(dma_env_h.gen_drv, num);
        master_seqs.add_seq(seq_basic);

        seq_len= new(dma_env_h.gen_drv, num);
        master_seqs.add_seq(seq_len);

        dma_env_h.run(master_seqs);

        repeat(5) @(posedge clk);

        $display("Simulation completed successfully!");
        $finish;
    end

endmodule