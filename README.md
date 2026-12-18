# Scan insertion and ATPG on ISCAS'89 benchmarks with Siemens Tessent

Hands-on DFT (Design for Test) flow using **Siemens Tessent Shell**: mux-D full-scan insertion followed by stuck-at ATPG, on ISCAS'89 sequential benchmark circuits.

> Only my own scripts, reports and screenshots are included. The Tessent tool, its documentation and license files are not.

## Flow

```
s27_syn.v ──► Scan_Script.do ──► s27_scan.v
(gate-level)   (Tessent Scan)    s27_scan.dofile + .testproc
                                         │
                                         ▼
                               ATPG_Script.do ──► patterns + statistics
                               (Tessent ATPG)
```

1. **Scan insertion** (`set_context dft -scan`): read netlist and cell library, check design rules, add one internal scan mode, stitch the chain, write the scan-inserted netlist and ATPG setup.
2. **ATPG** (`set_context patterns -scan`): read the scan netlist, load the scan setup, run design rule checks, generate stuck-at patterns, report coverage.

## Results

| Circuit | Flip-flops | Scan chains | Chain length | Fault model | Test coverage | Patterns |
|---------|-----------:|------------:|-------------:|-------------|--------------:|---------:|
| s27     | 3          | 1           | 3            | Stuck-at    | **100.00%**   | 9        |
| s298    | —          | —           | —            | —           | —             | —        |
| s38417  | —          | —           | —            | —           | —             | —        |

## s27 at a glance

Scan chain: `SI_0 → G7_reg → G6_reg → G5_reg → lockup latch → SO_0`, controlled by `scan_en`, clocked by `CK`.

![Gate-level schematic of s27 after scan insertion](s27/images/s27_gate_level_schematic.png)

## Key debugging lesson

The first ATPG run gave **5.56%** coverage with "No clocks have been defined". The `s27_scan.dofile` written by `write_atpg_setup` only *defines* Tcl procedures. They must be called explicitly:

```tcl
dofile s27_scan.dofile
tessent_scan_setup int_mode
```

| Run | Setup | Coverage | Clock-sequential patterns | CPU time |
|-----|-------|---------:|--------------------------:|---------:|
| 1 | dofile loaded, procs not called | 5.56% | 1 | 1081 s |
| 2 | `add_clocks 0 CK` added by hand | 96.30% | 15 | 1254 s |
| 3 | `tessent_scan_setup int_mode` called | **100.00%** | 0 | 10.9 s |

Full write-up: [s27/NOTES.md](s27/NOTES.md)

## Repository layout

```
s27/
  scripts/   Scan_Script.do, ATPG_Script.do
  setup/     s27_scan.dofile, s27_scan.testproc, s27_scan_chain_order.def
  netlist/   s27_syn.v (Synopsys DC), s27_scan.v (Tessent)
  patterns/  s27_patterns_ascii (final 9-pattern set)
  reports/   scan reports, final ATPG statistics, debug_history/
  images/    Tessent Visualizer screenshots
  NOTES.md   concepts and debugging notes
```

## Tools

Siemens Tessent Shell 2022.4, Nangate open cell library, ISCAS'89 benchmarks.
