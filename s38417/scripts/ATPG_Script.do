## s38417 stuck-at ATPG (copied from the s27 ATPG_Script.do)
## Run from the same run_cN folder, after Scan_Script.do.

set_context patterns -scan
read_verilog s38417_scan.v
read_cell_library ../Nandgate.tcelllib
set_current_design s38417

# The dofile only DEFINES procs. The next line CALLS them (the s27 fix).
dofile s38417_scan.dofile
tessent_scan_setup int_mode

set_system_mode analysis
report_scan_chains > scan_chains_atpg.txt

set_fault_type stuck
add_faults -all
create_patterns

report_clocks > clocks.txt
report_statistics -detailed_analysis > stat_detail.txt
write_faults au_faults.txt -class AU -replace
report_statistics > stat_atpg.txt
write_patterns s38417_patterns_ascii -ascii -replace
puts "ATPG completed successfully!"
