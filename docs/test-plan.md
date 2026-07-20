# Test Plan - Mini DMA SV Verification

## Objective

Verify that the mini DMA copies source memory words to destination memory for legal transfers and reports expected status for edge cases.

## Directed Tests

| Test | Purpose |
| --- | --- |
| `len_zero` | Define and check zero-length behavior |
| `len_one` | Smallest useful transfer |
| `len_max` | Maximum legal transfer |
| `back_to_back` | No stale state between transfers |
| `reset_mid_transfer` | Reset clears active transfer |
| `same_src_dst` | Source and destination are the same |

## Random Tests

- Random `src_addr`.
- Random `dst_addr`.
- Random `len`.
- Random memory contents.

## Scoreboard

Before each transfer, snapshot source memory. After `done`, compare destination memory against the expected copied data.
