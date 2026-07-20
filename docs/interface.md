# Mini DMA Interface

## Direct Configuration Interface

| Signal | Direction | Description |
| --- | --- | --- |
| `clk` | input | Clock |
| `rst_n` | input | Active-low reset |
| `start` | input | Start a transfer |
| `src_addr` | input | Source word address |
| `dst_addr` | input | Destination word address |
| `len` | input | Number of words to copy |
| `busy` | output | Transfer in progress |
| `done` | output | Transfer completed |
| `error` | output | Illegal transfer request |

## Default Scope

- Word-based transfer.
- Single outstanding transfer.
- No APB registers.
- No interrupt yet.
- Memory model may be testbench-owned in Phase 2.
