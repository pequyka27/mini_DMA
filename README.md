# Mini-DMA Controller RTL & SystemVerilog Verification

Pipelined memory-to-memory DMA controller (`dma_top`) with a decoupled `dma_read` / `dma_fifo` (depth 128) / `dma_write` datapath and a class-based, self-checking SystemVerilog testbench.

## Architecture

```text
  dma_seq_master -> dma_drv -> [ dma_top ] <-> dma_ram_drv / dma_ram
                                    |
                                 dma_mon
                           +--------+--------+
                           v                 v
                        dma_sb            dma_cov
```

## Verification Results (Vivado `xsim`, `NUM=500`, seed `1`)

| Metric | Result |
| :--- | :--- |
| Total DMA Transfers | **3,500** (`7` sequences × `500`) |
| Scoreboard Checks | **744,936 passed / 0 failed** (`TEST PASSED`) |
| Functional Coverage (`dma_cov`) | **100.00%** |

## Synthesis & PPA (Vivado OOC, Zynq-7000 `xc7z020clg400-1`)

| Metric | Before BRAM Refactor | After BRAM Refactor (`dma_fifo.sv`) |
| :--- | :---: | :---: |
| Slice LUTs | `1,470` (`2.76%`) | **`210`** (`0.39%`) |
| Slice Registers (FF) | `4,363` (`4.10%`) | **`215`** (`0.20%`) |
| Block RAM (`RAMB18E1`) | `0` | **`0.5`** (`1 × RAMB18E1`) |
| Inferred Latches / Warnings | `0` / `3` | **`0` / `0`** (clean `slang` & Vivado) |
| Post-Synth Fmax (`100 MHz` clk) | `174.6 MHz` (`WNS +4.273 ns`) | **`211.3 MHz`** (`WNS +5.267 ns`) |

## Test Sequences (`dma_test`)

| Sequence | Description |
| :--- | :--- |
| `dma_seq_random_basic` | Constrained-random transfers (`src_addr`, `dst_addr`, `len`) |
| `dma_seq_direct_len` | Directed corner lengths: `len=0` (`error`), `len=1`, `len=128` |
| `dma_seq_random_rstn` | Reset-enabled random stimulus |
| `dma_seq_addr_overlap` | Overlapping source/destination address (`src_addr == dst_addr`) |
| `dma_seq_addr_min` | Minimum base address (`src_addr == 0x0000`) with max length (`128`) |
| `dma_seq_addr_max` | Maximum source base address in configured range |
| `dma_seq_b2b` | Back-to-back single-word (`len=1`) transfers |

## Quick Run

From `sim/`:

```bat
cd sim
xvlog -sv -f filelist.f
xelab dma_tb_top -debug typical -s dma_tb_top_sim
xsim dma_tb_top_sim -sv_seed 1 -runall
```
