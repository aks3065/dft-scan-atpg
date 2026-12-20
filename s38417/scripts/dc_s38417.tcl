# Synopsys DC: synthesize s38417 with the Nangate library (same flow as s27)
# Run from the folder that has s38417.v:   dc_shell -f dc_s38417.tcl | tee dc.log

set target_library   {NangateOpenCellLibrary_typical.db}
set link_library     {* NangateOpenCellLibrary_typical.db}

read_verilog s38417.v
current_design s38417
link

# Simple constraints (no constraints.sdc needed): 10 ns clock on CK
create_clock -name CK -period 10 [get_ports CK]
set_input_delay  1 -clock CK [remove_from_collection [all_inputs] [get_ports CK]]
set_output_delay 1 -clock CK [all_outputs]

check_design > check_design.rpt

# Avoid "assign" statements in the netlist (cleaner for Tessent)
set_fix_multiple_port_nets -all -buffer_constants

compile

change_names -rules verilog -hierarchy

# Flop count check (expect about 1,564: DC deletes 72 flops that drive nothing)
echo "Flip-flops after synthesis:"
echo [sizeof_collection [all_registers]]
report_reference > reference_report.rpt
report_area      > area_report.rpt
report_timing    > timing_report.rpt

write -format verilog -hierarchy -output s38417_syn.v
exit
