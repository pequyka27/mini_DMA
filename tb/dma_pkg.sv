package dma_pkg;
    `include "components/dma_tx.sv"
    `include "ram/dma_ram.sv"


    `include "components/dma_seq.sv"
    `include "components/dma_drv.sv"
    `include "ram/dma_ram_drv.sv"
    `include "components/dma_mon.sv"
    `include "components/dma_sb.sv"
    `include "components/dma_cov.sv"
    `include "components/dma_env.sv"
    `include "components/dma_test.sv"
endpackage