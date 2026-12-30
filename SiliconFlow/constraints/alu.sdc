set T 20.0
if {[info exists ::env(CLOCK_PERIOD)]} {set T $::env(CLOCK_PERIOD)}
create_clock -name core -period $T [get_ports clk]
set inputs [get_ports {a[*] b[*] op[*] in_valid rst}]
set_input_delay -clock core -min 0.3 $inputs
set_input_delay -clock core -max 2.0 $inputs
set_output_delay -clock core -min -0.15 [all_outputs]
set_output_delay -clock core -max 2.0 [all_outputs]
set_clock_uncertainty -setup 0.25 [get_clocks core]
set_clock_uncertainty -hold 0.08 [get_clocks core]
set_input_transition 0.15 $inputs
set_clock_transition 0.10 [get_clocks core]
set_load 0.03 [all_outputs]
set_max_transition 1.5 [current_design]
set_max_fanout 16 [current_design]
