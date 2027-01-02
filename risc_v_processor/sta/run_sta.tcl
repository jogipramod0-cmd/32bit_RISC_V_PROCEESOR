# Read SKY130HD standard cell library
read_liberty ~/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Read synthesized netlist
read_verilog synthesis/riscv_synth.v

# Select top module
link_design riscv_top

# Read timing constraints
read_sdc sta/riscv_constraints.sdc

# Check design setup
check_setup

# Setup timing report
report_checks -path_delay max

# Hold timing report
report_checks -path_delay min

# Timing summary
report_worst_slack -max
report_worst_slack -min
report_tns
