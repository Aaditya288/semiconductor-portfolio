read_liberty build/sky.lib
set design $::env(TOP)
read_verilog results/$design.sky.v
link_design $design
create_clock -name core -period 20 [get_ports clk]
set data {}
foreach p [all_inputs] {
    if {[get_property $p name] ne "clk"} { lappend data $p }
}
set_input_delay -clock core -max 2 $data
set_input_delay -clock core -min 0.2 $data
set_input_transition 0.1 $data
set_output_delay -clock core -max 2 [all_outputs]
set_output_delay -clock core -min -0.2 [all_outputs]
set_load 0.02 [all_outputs]
check_setup -verbose
report_checks -path_delay max -digits 3
report_checks -path_delay min -digits 3
