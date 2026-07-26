# Mini DMA SystemVerilog Verification'

A class-based self-checking testbench for a mini direct-interface DMA controller.

---

## DUT Overview

The DUT (`dma_top`) performs word-based memory copy from a source address to a destination address using a split reader/writer pipeline, which provides low latency:

- **Reader** (`dma_read`): Reads words sequentially from `src_addr`, pushes them into an internal FIFO.
- **FIFO** (`dma_fifo`, depth=128): Decouples reader and writer for near 1-word/cycle throughput.
- **Writer** (`dma_write`): Pops words from the FIFO, writes them sequentially to `dst_addr`.
- All modules are synchronous to `clk` with an active-low asynchronous reset `rstn`.

## Interface

| Signal | Direction | Width | Description |
|:---|:---:|:---:|:---|
| `clk` | input | 1 | Clock |
| `rstn` | input | 1 | Active-low async reset |
| `start` | input | 1 | Pulse to begin a transfer |
| `src_addr` | input | 32 | Source base address |
| `dst_addr` | input | 32 | Destination base address |
| `len` | input | 32 | Number of words to copy |
| `rd_data` | input | 32 | Read data from external RAM |
| `busy` | output | 1 | High while transfer is in progress |
| `done` | output | 1 | Pulse when transfer completes |
| `error` | output | 1 | High when `start` is illegal (`len=0`, `len>128`, or `busy`) |
| `rd_addr` | output | 32 | Current read address to RAM |
| `rd_en` | output | 1 | Read enable to RAM |
| `wt_addr` | output | 32 | Current write address to RAM |
| `wt_en` | output | 1 | Write enable to RAM |
| `wt_data` | output | 32 | Write data to RAM |

---

## Testbench Architecture
dma_env= (dma_seq_master -> gen_drv mailbox -> dma_drv -> dma_if -> DUT -> dma_if -> dma_mon -> mon_sb maibox-> dma_sb)

dma_test= (dma_env+ dma_seq +dma_ram)

### Components

| Class | File | Role |
|:---|:---|:---|
| `dma_tx` | `components/dma_tx.sv` | Transaction holds all signal values with randomization constraints |
| `dma_seq` (virtual) | `components/dma_seq.sv` | Abstract sequence base class |
| `dma_seq_master` | `components/dma_seq.sv` | Composite sequence runs a list of sub-sequences in order |
| `dma_drv` | `components/dma_drv.sv` | Drives `start`, `src_addr`, `dst_addr`, `len` onto the DUT interface |
| `dma_mon` | `components/dma_mon.sv` | Observes all DUT signals each clock cycle, sends to scoreboard |
| `dma_sb` | `components/dma_sb.sv` | Self-checking scoreboard predicts expected `rd_addr`/`wt_addr`/`wt_data` and compares against DUT |
| `dma_ram` | `ram/dma_ram.sv` | Virtual memory model shared by driver and scoreboard |
| `dma_ram_drv` | `ram/dma_ram_drv.sv` | Responds to DUT `rd_en`/`wt_en` using `dma_ram` model |
| `dma_env` | `components/dma_env.sv` | Instantiates and connects all components; owns the RAM model |
| `dma_test` | `components/dma_test.sv` | Top-level test class - builds sequences and launches `dma_env` |

---

## Test Sequences

| Sequence | Description |
|:---|:---|
| `dma_seq_random_basic` | Fully constrained-random transfers, `rstn` always high |
| `dma_seq_direct_len` | Directed: covers `len=0` (error), `len=1` (minimum), `len=128` (maximum) |
| `dma_seq_random_rstn` | Random reset injected mid-transfer |
| `dma_seq_addr_overlap` | Source and destination address overlap (`src_addr == dst_addr`) |
| `dma_seq_addr_min` | Transfer starting at address `0x0000` with maximum length |
| `dma_seq_addr_max` | Transfer starting at the highest address in the source range |
| `dma_seq_b2b` | Back-to-back single-word (`len=1`) transfers to perform a stresses pipeline drain |

---

## How to Run

From the `sim/` directory:

### 1. Compile & Elaborate

```powershell
xvlog -sv -f filelist.f; xelab dma_tb_top -debug typical -s tb_top
```

### 2. Run Simulation

```powershell
# Default (NUM=10, SEED=1)
xsim tb_top -runall

# Custom number of iterations and seed
xsim tb_top -runall -testplusarg '"NUM=100"' -testplusarg '"SEED=9999"'
```