read_liberty ~/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog synthesis/riscv_synth.v

link_design riscv_top

read_sdc sta/riscv_constraints.sdc

puts "\n===== MISSING INPUT DELAYS ====="
check_setup -no_input_delay -verbose

puts "\n===== MISSING OUTPUT DELAYS ====="
check_setup -no_output_delay -verbose

puts "\n===== UNCONSTRAINED ENDPOINTS ====="
check_setup -unconstrained_endpoints -verbose
