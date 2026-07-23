`timescale 1ns/100ps

import dma_pkg::*;

module mini_dma_tb_top ();
    logic clk, rstn;

    dma_if dma_if_h(clk, rstn);

    dma_ram dma_ram_h;
    dma_env dma_env_h;

    mini_dma dut (.clk(dma_if_h.clk),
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

        dma_env_h.run();

        repeat(5) @(posedge clk);

        $display("Simulation completed successfully!");
        $finish;
    end

//virtual dma_if.DRIVER dma_if_drv_h, virtual dma_if.DRIVER dma_if_mem_drv_h, virtual dma_if.MONITOR dma_if_mon_h, dma_ram dma_ram_h, int num
    
endmodule