# Stuck-at ATPG for the scan-inserted s27 (Tessent Shell)
# Run: tessent -shell -dofile ATPG_Script.do -log atpg.log -replace
# Note: s27_scan.dofile only defines procs; tessent_scan_setup int_mode calls them.

set_context patterns -scan
read_verilog s27_scan.v
read_cell_library Nandgate.tcelllib
set_current_design s27
dofile s27_scan.dofile
tessent_scan_setup int_mode
set_system_mode analysis
report_scan_chains
set_fault_type stuck
add_faults -all
create_patterns
report_clocks > clocks.txt
report_input_constraints > constraints.txt
report_statistics -detailed_analysis > stat_detail.txt
write_faults au_faults.txt -class AU -replace
report_statistics > stat_atpg.txt
write_patterns s27_patterns_ascii -ascii -replace
puts "ATPG completed successfully!"
open_visualizer
