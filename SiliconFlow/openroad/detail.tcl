detailed_route -via_in_pin_bottom_layer li1 -via_in_pin_top_layer li1 -droute_end_iter 3 -drc_report_iter_step 1 -output_drc $out/route.drc -output_maze $out/maze.log -verbose 1
write_db $out/final.odb
write_def $out/final.def
write_cdl -masters [list $::env(HD)/cdl/sky130_fd_sc_hd.cdl] $out/final.cdl
write_verilog -remove_cells {sky130_fd_sc_hd__fill_* sky130_fd_sc_hd__tap*} $out/final.v
write_sdc $out/final.sdc
write_abstract_lef $out/final.lef
check_antennas -report_file $out/antenna.rpt
extract_parasitics -ext_model_file $::env(PDK_ROOT)/sky130A/libs.tech/openlane/rules.openrcx.sky130A.nom.magic
write_spef $out/final.spef
read_spef $out/final.spef
timing routed
report_clock_skew
if {$::env(CLOCK_PERIOD)==20} {read_vcd -scope check results/$design.vcd}
report_power
write_sdf $out/final.sdf
foreach net {VDD VSS} {check_power_grid -net $net}
