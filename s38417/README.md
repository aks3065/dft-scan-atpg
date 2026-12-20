# s38417: DFT chain-count study

Largest ISCAS'89 benchmark: 28 inputs, 106 outputs, 1,636 D flip-flops, 22,179 gates.
Plan: scan insertion with 1, 4, 8 and 16 chains, stuck-at and transition ATPG, compare results.

## What is here

```
source/   s38417.bench  original ISCAS'89 file
          s38417.v      Verilog made from it (clock = CK, no reset, like s27)
          bench2v.py    the converter (python3 bench2v.py s38417.bench s38417 s38417.v)
scripts/  dc_s38417.tcl   Synopsys DC synthesis with Nangate
          Scan_Script.do  Tessent scan insertion (CHAIN_COUNT at the top)
          ATPG_Script.do  Tessent stuck-at ATPG (includes tessent_scan_setup int_mode)
```

## Week 1: get s38417 running with 1 chain

**Step 1. Make a lab folder**

```
s38417_lab/
  Nandgate.tcelllib          (same one you used for s27)
  run_c1/
    Scan_Script.do
    ATPG_Script.do
  synth/
    s38417.v
    dc_s38417.tcl
    NangateOpenCellLibrary_typical.db   (or set the path in the script)
```

**Step 2. Synthesize with DC** (inside `synth/`)

```
dc_shell -f dc_s38417.tcl | tee dc.log
```

Check the line printed after "Flip-flops after synthesis:". Expect about **1,564**, not 1,636.
That is normal: 72 flops in s38417 drive nothing, so DC removes them. Write down the number.

Then copy the result one folder up: `cp s38417_syn.v ..`

**Step 3. Scan insertion with 1 chain** (inside `run_c1/`)

```
tessent -shell -dofile Scan_Script.do | tee scan.log
```

Check `dft_reports/scan_chains_report.txt`: 1 chain, length = your flop count from step 2.

**Step 4. Stuck-at ATPG** (same folder)

```
tessent -shell -dofile ATPG_Script.do | tee atpg.log
```

**Step 5. Check these 3 things**

1. `scan_chains_atpg.txt` shows 1 chain (ATPG sees the chain).
2. In `stat_atpg.txt`, the patterns are **basic**, with 0 clock-sequential. If you see clock-sequential patterns, the `tessent_scan_setup int_mode` line did not run.
3. Test coverage is high (expect well above 95%). Note the coverage and pattern count.

**Step 6. Send back** `stat_atpg.txt`, `scan_chains_report.txt` and the DC flop count.
These fill row 1 of the results table.

## Results (filled in as runs finish)

| Chains | Longest chain | Stuck-at coverage | Stuck-at patterns | Transition coverage | Transition patterns |
|-------:|--------------:|------------------:|------------------:|--------------------:|--------------------:|
| 1      |               |                   |                   |                     |                     |
| 4      |               |                   |                   |                     |                     |
| 8      |               |                   |                   |                     |                     |
| 16     |               |                   |                   |                     |                     |
