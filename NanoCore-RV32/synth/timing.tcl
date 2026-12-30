set top $::env(TOP)
read_liberty build/sky.lib
read_verilog build/$top.sky.v
link_design $top
create_clock -name cpu_clk -period 20 [get_ports clk]
set_input_delay -clock cpu_clk 2 [get_ports {insn* rdata* reset}]
set_input_transition 0.1 [get_ports {insn* rdata* reset}]
set_output_delay -clock cpu_clk 2 [all_outputs]
set_load 0.02 [all_outputs]
check_setup -verbose
report_checks -path_delay max -fields {slew cap} -digits 3
report_checks -from [all_registers -clock_pins] -to [all_registers -data_pins] -path_delay max -digits 3
exit
