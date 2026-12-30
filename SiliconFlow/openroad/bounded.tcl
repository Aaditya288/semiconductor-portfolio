set out $::env(OUT)
set design $::env(DESIGN)
source sta/report.tcl
read_liberty $::env(LIB)
read_db $out/pre.odb
read_sdc constraints/alu.sdc
set_propagated_clock [all_clocks]
source openroad/setRC.tcl
set_wire_rc -layer met2
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.3
global_route -verbose -congestion_iterations 50 -congestion_report_file $out/congestion.rpt
detailed_route -droute_end_iter 1 -output_drc $out/route.drc -verbose 1
source openroad/export.tcl
