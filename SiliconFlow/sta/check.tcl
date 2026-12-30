read_liberty $::env(LIB)
read_verilog $::env(NETLIST)
link_design alu
read_sdc constraints/alu.sdc
if {[info exists ::env(SPEF)]} {
  set_propagated_clock [all_clocks]
  read_spef $::env(SPEF)
}
check_setup
report_checks -path_delay max -digits 4
report_checks -path_delay min -digits 4
report_tns
report_check_types -max_slew -max_capacitance -violators
exit
