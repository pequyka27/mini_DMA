# Mini DMA SystemVerilog Random Verification

Phase: 2 - SystemVerilog OOP and Random Verification

Public repo target: `mini-dma-sv-verif`

## Goal

Build a small direct-interface DMA and verify it with a SystemVerilog class-based self-checking environment. This is the bridge between simple RTL projects and the later APB/UVM DMA capstone.

## DUT Scope

- Direct config signals: `start`, `src_addr`, `dst_addr`, `len`.
- Status signals: `busy`, `done`, `error`.
- Word-based copy between simple memory models.
- No APB, no UVM, no RAL in this phase.

## Verification Components

- `DmaTransaction`
- Generator
- Driver
- Monitor
- Scoreboard
- Directed sequence
- Random sequence

## Tests

- Length 0, 1, and maximum legal length.
- Aligned source and destination addresses.
- Back-to-back transfers.
- Reset during transfer.
- 100 then 1000 constrained-random transfers.

## Done Criteria

- Scoreboard predicts final destination memory independently.
- Pass/fail does not require waveform inspection.
- Random seed is printed in logs.

## How to run

From the `sim/` directory:

### 1. Compile & Elaborate
```powershell
xvlog -sv -f filelist.f
xelab dma_tb_top -debug typical -s tb_top
```
<!-- cd sim; xvlog -sv -f filelist.f; xelab dma_tb_top -debug typical -s tb_top; xsim tb_top -runall -testplusarg '"NUM=20"' -->
### 2. Run Simulation

- **Run All Testcases (Default Master Sequence):**
  ```powershell
  xsim tb_top -runall -testplusarg '"NUM=20"' -testplusarg '"SEED=9999"'
  ```

- **Run Specific Testcase (`TESTNAME`):**
  - **Basic Random Test:**
    ```powershell
    xsim tb_top -runall -testplusarg '"NUM=20"' -testplusarg '"TESTNAME=basic"'
    ```
  - **Directed Length Test:**
    ```powershell
    xsim tb_top -runall -testplusarg '"NUM=20"' -testplusarg '"TESTNAME=direct_len"'
    ```
  - **Random Reset Test:**
    ```powershell
    xsim tb_top -runall -testplusarg '"NUM=20"' -testplusarg '"TESTNAME=rstn"'
    ```