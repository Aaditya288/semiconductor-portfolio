set hd $::env(HD)
set out $::env(OUT)
set design $::env(DESIGN)
source sta/report.tcl
read_lef $hd/techlef/sky130_fd_sc_hd__nom.tlef
read_lef $hd/lef/sky130_fd_sc_hd.lef
read_liberty $::env(LIB)
read_def $out/cts.def
read_sdc constraints/alu.sdc
set_propagated_clock [all_clocks]
source openroad/setRC.tcl
set_wire_rc -layer met2
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.3
add_global_connection -net VDD -inst_pattern .* -pin_pattern {^(VPWR|VPB)$} -power
add_global_connection -net VSS -inst_pattern .* -pin_pattern {^(VGND|VNB)$} -ground
foreach n [[ord::get_db_block] getNets] {if {[$n getName] in {zero_ one_} && [llength [$n getITerms]]==0 && [llength [$n getBTerms]]==0} {odb::dbNet_destroy $n}}
global_route -verbose -congestion_iterations 50 -congestion_report_file $out/congestion.rpt
estimate_parasitics -global_routing
filler_placement {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1}
global_connect
check_placement -verbose
write_db $out/pre.odb
source openroad/route.tcl
