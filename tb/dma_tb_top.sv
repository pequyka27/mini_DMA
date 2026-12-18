`timescale 1ns/100ps

import dma_pkg::*;

module dma_tb_top ();
    logic clk, rstn;

    dma_test dma_test_h;

    dma_if dma_if_h(.clk(clk),
                    .rstn(rstn));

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
            #5 clk = ~clk;
        end
    end

    int num;
    initial begin
        if (!$value$plusargs("NUM=%d", num))
            num = 500;
        $display("=== START TEST (N=%0d) ===", num);
    end

    initial begin
        clk= 0;
        rstn= 0;

        repeat(2) @(posedge clk);
        rstn= 1;
        repeat(2) @(posedge clk);

        dma_test_h= new(.dma_if_drv_h(dma_if_h.DRIVER),
                        .dma_if_mem_drv_h(dma_if_h.RAM_DRIVER),
                        .dma_if_mon_h(dma_if_h.MONITOR),
                        .num(num));
        
        dma_test_h.run();

        repeat(2) @(posedge clk);
        $finish;
    end

endmodule
