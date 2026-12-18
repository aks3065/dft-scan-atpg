# s27: notes

s27 is the smallest ISCAS'89 sequential benchmark: 4 inputs (G0–G3), 1 output (G17), 3 D flip-flops (G5, G6, G7) and 10 gates. After synthesis with the Nangate library it maps to 7 combinational cells.

## 1. Scan insertion results

| Report | What it shows |
|--------|---------------|
| `scan_elements_report.txt` | All 3 flops (G5_reg, G6_reg, G7_reg) are usable leaf cells on `+CK`. None rejected. |
| `scan_chains_report.txt` | One chain in `int_mode`: input `/SI_0`, output `/SO_0`, length 3. |
| `scan_enable_report.txt` | New primary input `/scan_en` drives the chain directly. |
| `scan_cells_report.txt` | Chain order and cell types (below). |

**Chain order** (cell 0 is nearest scan-out):

```
SI_0 → [buffer] → G7_reg (cell 2) → G6_reg (cell 1) → G5_reg (cell 0) → lockup latch → SO_0
```

- Flops were swapped for **SDFF_X1** mux-D scan flops (D, SI, SE, CK).
- Tessent added a **BUF_X1** persistent buffer after `SI_0`.
- Tessent added a **DLL_X2** lockup latch at the end of the chain.

## 2. Lockup latch

The latch is transparent while CK is low. It holds the last flop's old value during the high phase and only passes the new value after CK falls. So `SO_0` changes half a cycle away from the next rising edge, which protects **hold timing** against clock skew at whatever samples `SO_0` next. It adds no extra shift cycle.

## 3. Basic vs clock-sequential patterns

- **Shift clock:** a CK pulse with `scan_en = 1`. Flops pass bits along the chain.
- **Capture clock:** a CK pulse with `scan_en = 0`. Flops capture the logic's output through D.
- **Basic pattern:** shift in, **one** capture clock, shift out.
- **Clock-sequential pattern:** **two or more** capture clocks in a row. Needed only when some flops can't be loaded directly (non-scan flops) or for multi-cycle fault models.

In a full-scan design with stuck-at faults, all patterns should be basic.

## 4. Debugging the ATPG setup

**Run 1: 5.56% coverage.** `report_clocks` said *"No clocks have been defined."* The three flops were classified as tied-X, so 94 faults were marked AU (tied cells).

**Run 2: 96.30% coverage** after adding `add_clocks 0 CK` by hand. But 15 of 16 patterns were clock-sequential and the run took about 21 minutes. ATPG was treating the flops as non-scan.

**Root cause:** `s27_scan.dofile` contains only `proc` definitions (`tessent_scan_common`, `tessent_scan_int_mode_mode`, `tessent_scan_setup`). Running `dofile` defines them but never calls them, so no clock, scan group or scan chain was added.

**Fix:**

```tcl
dofile s27_scan.dofile
tessent_scan_setup int_mode
```

**Run 3: 100% coverage**, 9 basic patterns, 0 AU faults, 10.9 s.

## 5. Final fault classes

| Class | Count | Meaning |
|-------|------:|---------|
| DS (detected by simulation) | 70 | Caught by the 9 ATPG patterns |
| DI-SCAN | 24 | Faults on the scan path, caught by the chain test |
| DI-SEN | 4 | Faults on `scan_en` wiring |
| DI-CLK | 10 | Faults on clock lines |
| AU | 0 | — |

## 6. Screenshots

| | |
|---|---|
| Top-level block with the new scan pins | ![](images/s27_top_level.png) |
| Per-instance coverage before the fix (96.30%: G5, G6 and the latch below 100%) | ![](images/s27_instance_coverage_before_fix.png) |
| Per-instance coverage after the fix (every cell 100%) | ![](images/s27_instance_coverage.png) |

## 7. Generated patterns

`patterns/s27_patterns_ascii` holds the final pattern set (Tessent ASCII format):

- **CHAIN_TEST** (2 patterns): shift `010` and `101` through the chain and check they come out unchanged. This is what detects the DI-SCAN and DI-SEN faults.
- **SCAN_TEST** (9 patterns): each one loads the chain, forces the primary inputs, measures the outputs, then (where needed) pulses `CK` once to capture and unloads the chain.
- Simulation mode is `combinational, seq_depth = 0`, which confirms every pattern is a basic scan pattern.
- Tessent reports one **D5** warning (non-scan memory element). That is the lockup latch, which is expected.
