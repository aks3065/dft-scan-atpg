# Stuck-at ATPG for the scan-inserted s27 (Tessent Shell)
# Run: tessent -shell -dofile ATPG_Script.do -log atpg.log -replace

set_context patterns -scan
read_verilog s27_scan.v
read_cell_library Nandgate.tcelllib
set_current_design s27

# Load the setup written by write_atpg_setup, then CALL it.
# The dofile only defines Tcl procs; without this call, no clock,
# scan group or scan chain is defined.
dofile s27_scan.dofile
tessent_scan_setup int_mode

set_system_mode analysis
report_scan_chains
report_scan_cells

set_fault_type stuck
add_faults -all
create_patterns

report_statistics -detailed_analysis > stat_atpg.txt
report_clocks > clocks.txt
write_faults au_faults.txt -class AU -replace
write_patterns s27_patterns_ascii -ascii -replace

puts "ATPG completed successfully!"
open_visualizer
