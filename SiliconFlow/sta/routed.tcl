set out $::env(OUT)
set design $::env(DESIGN)
source sta/report.tcl
read_liberty $::env(LIB)
read_db $out/final.odb
read_sdc constraints/alu.sdc
set_propagated_clock [all_clocks]
read_spef $out/final.spef
check_setup
timing period$::env(CLOCK_PERIOD)
report_clock_skew
read_vcd -scope check $out/period$::env(CLOCK_PERIOD).vcd
report_power
