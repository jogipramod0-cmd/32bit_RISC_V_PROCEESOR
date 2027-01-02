# Clock definition: 50 MHz
create_clock -name clk -period 20 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.5 [get_clocks clk]

# Reset input delay
set_input_delay 2 -clock clk [get_ports reset]

# Output delays
set_output_delay 2 -clock clk [get_ports {debug_pc[*] debug_instruction[*]}]

