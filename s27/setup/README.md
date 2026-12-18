# ATPG setup files (written by Tessent during scan insertion)

- `s27_scan.dofile`: from `write_atpg_setup s27_scan`. Defines the clock, scan group and scan chain inside Tcl procs. Call `tessent_scan_setup int_mode` after loading it.
- `s27_scan.testproc`: timeplate (40 ns period, CK pulse at 20 ns) plus the `shift` and `load_unload` procedures (scan_en = 1, 3 shift cycles).
- `s27_scan_chain_order.def`: ScanDEF from `write_scan_order`, for place-and-route scan reordering. Chain: buffer → G7_reg → G6_reg → G5_reg → lockup latch.
