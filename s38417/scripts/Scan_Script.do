## s38417 scan insertion (copied from the s27 Scan_Script.do)
## Folder layout in the lab:
##   s38417_lab/Nandgate.tcelllib
##   s38417_lab/s38417_syn.v
##   s38417_lab/run_c1/   <- run this script from here
## For week 2, copy run_c1 to run_c4, run_c8, run_c16 and change CHAIN_COUNT.

# Number of scan chains for this run
set CHAIN_COUNT 1

# Path to gate-level netlist (one folder up)
set NETLIST_PATH "../s38417_syn.v"

# Path to cell library (MDT file)
set CELL_LIB_PATH "../Nandgate.tcelllib"

# Path to save reports
set REPORT_DIR "dft_reports"
file mkdir $REPORT_DIR

# Path to save the final output design
set OUTPUT_NETLIST_PATH "s38417_scan.v"

# Set DFT context
set_context dft -scan

# Read gate-level netlist
if {![file exists $NETLIST_PATH]} {
    puts "Error: Gate-level netlist '$NETLIST_PATH' not found!"
    exit 1
}
read_verilog $NETLIST_PATH

# Read cell library
if {![file exists $CELL_LIB_PATH]} {
    puts "Error: Cell library '$CELL_LIB_PATH' not found!"
    exit 1
}
read_cell_library $CELL_LIB_PATH

# Set current design
set_current_design s38417

# Set design Level
set_design_level top

# Analyze control signals for DFT
analyze_control_signals -auto

# Check design rules for DFT
check_design_rules

# Configure scan insertion options
set_scan_insertion_options -si_port_format "SI_%d"
set_scan_insertion_options -so_port_format "SO_%d"

# Add internal scan mode with CHAIN_COUNT chains
add_scan_mode int_mode -type internal -chain_count $CHAIN_COUNT

# Analyze scan chains
analyze_scan_chains

# Insert test logic
insert_test_logic -write_in_tsdb on

# Write ATPG setup files
write_atpg_setup s38417_scan -replace

# Write SCANDEF file
write_scan_order s38417_scan_chain_order.def -replace

# Generate reports
report_scan_elements > "${REPORT_DIR}/scan_elements_report.txt"
report_scan_chains   > "${REPORT_DIR}/scan_chains_report.txt"
report_scan_cells    > "${REPORT_DIR}/scan_cells_report.txt"
report_scan_enable   > "${REPORT_DIR}/scan_enable_report.txt"

# Write final design
write_design -output_file $OUTPUT_NETLIST_PATH -replace

puts "DFT scan insertion completed successfully! Chains: $CHAIN_COUNT"
