set hd $::env(HD)
set out $::env(OUT)
set design $::env(DESIGN)
set util $::env(UTIL)
source sta/report.tcl
read_lef $hd/techlef/sky130_fd_sc_hd__nom.tlef
read_lef $hd/lef/sky130_fd_sc_hd.lef
read_liberty $::env(LIB)
read_verilog results/$design.v
link_design alu
read_sdc constraints/alu.sdc
check_setup
timing synth
initialize_floorplan -utilization $util -aspect_ratio 1 -core_space 12 -site unithd
source openroad/make_tracks.tcl
source openroad/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.3
add_global_connection -net VDD -inst_pattern .* -pin_pattern {^(VPWR|VPB)$} -power
add_global_connection -net VSS -inst_pattern .* -pin_pattern {^(VGND|VNB)$} -ground
tapcell -distance 14 -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1
global_connect
source openroad/pdn.tcl
pdngen
place_pins -hor_layers met3 -ver_layers met2
write_def $out/floorplan.def
set_wire_rc -layer met2
set_dont_use {sky130_fd_sc_hd__lpflow* sky130_fd_sc_hd__probe*}
global_placement -density [expr {$util/100.0+0.12}] -timing_driven
estimate_parasitics -placement
repair_design
detailed_placement
check_placement -verbose
estimate_parasitics -placement
timing placed
write_def $out/placed.def
clock_tree_synthesis -root_buf sky130_fd_sc_hd__clkbuf_8 -buf_list {sky130_fd_sc_hd__clkbuf_2 sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8} -sink_clustering_enable -sink_clustering_size 10
set_propagated_clock [all_clocks]
detailed_placement
estimate_parasitics -placement
repair_timing -setup
repair_timing -hold
detailed_placement
estimate_parasitics -placement
report_cts
report_clock_skew
timing cts
write_def $out/cts.def
foreach n [[ord::get_db_block] getNets] {if {[$n getName] in {zero_ one_} && [llength [$n getITerms]]==0 && [llength [$n getBTerms]]==0} {odb::dbNet_destroy $n}}
global_route -verbose -congestion_iterations 50 -congestion_report_file $out/congestion.rpt
estimate_parasitics -global_routing
filler_placement {sky130_fd_sc_hd__fill_8 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1}
global_connect
check_placement -verbose
write_db $out/pre.odb
source openroad/route.tcl
