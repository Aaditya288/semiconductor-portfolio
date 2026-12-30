proc timing {stage} {
 puts "STAGE $stage"
 foreach type {max min} {
   report_checks -path_delay $type -fields {net cap slew fanout input_pins} -format full_clock_expanded -digits 4
   report_worst_slack -$type -digits 4
   if {$type eq "max"} {report_tns -digits 4}
   report_checks -path_delay $type -slack_max 0 -group_count 500 -format end > $::out/$stage.$type.rpt
 }
 report_check_types -max_slew -max_capacitance -max_fanout -violators
 report_design_area
}
