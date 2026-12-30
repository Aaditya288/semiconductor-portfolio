# Engineering audit

**Highest completed stage: GDSII stream-out, re-read, physical checks and extracted STA on four layouts.** Implementation ran through direct Tcl. No overall signoff pass is claimed. Tool revisions and the TT library digest are in reports/versions.log. Paths below use B for layouts/base_20_45 and S for layouts/split_20_45.

|Stage|Expected|Observed|Status|Tool and evidence|Remaining issue|
|---|---|---|---|---|---|
|RTL compile|Both elaborate|Both compiled|PASS|Icarus 12, reports/test.log|None observed|
|Functional simulation|Exact outputs each edge|14,100 comparisons each|PASS|Icarus 12, reports/test.log|Finite tests|
|Random verification|Replay both streams|10,000 seeded clocks each|PASS|Python 3.12.16, reference_model/generate.py, results/*.mem, reports/test.log|Includes bubbles and reset|
|Directed, signed, flags|Boundary cross product|16 opcodes × 16 × 16|PASS|Icarus 12, reports/test.log|No percentage claim|
|Reset, latency and valid|Match delayed queue|12,055 and 12,042 valid outputs|PASS|Icarus 12, reports/test.log|Synchronous only|
|Lint|No errors|Upper product bits unused|PASS|Verilator 5.054, reports/openlane.log|Intentional truncation|
|Logic synthesis|No latch or unresolved module|4,682 and 4,718 generic cells|PASS|Yosys 0.52, reports/*.synth.log|Generic counts only|
|SKY130 mapping|All functions mapped|3,694 and 3,738 mapped cells|PASS|Yosys 0.52 and ABC, reports/*.synth.log|TT mapping|
|Baseline generic equivalence|All compared signals proven|171 proven|PASS|Yosys 0.52, reports/base.formal.log|Generic only|
|Split generic comparison|Proof completes|Timed out, rerun incomplete|FAIL|Yosys 0.52, reports/split.formal.log|Inconclusive|
|Generic export round trip|Both exports equivalent to fresh synthesis|171 and 221 proven|PASS|Yosys 0.52, reports/*.roundtrip.log|Same synthesis recipe|
|Technology-mapped formal proof|Full library equivalence|No proof|NOT EXECUTED|No log|Functional checks only|
|Mapped gate simulation|Zero mismatch|14,100 cycles each|PASS|Icarus 12, reports/gates.log|Zero delay|
|Buffered gate simulation|Same oracle|Both 45% netlists passed|PASS|Icarus 12, reports/pregate.log, netlist-hashes.log, split-postgate.log|Baseline simulated file is byte-identical to routed Verilog|
|Timing simulation|Annotated outputs resolve|X at first checked edge|FAIL|Icarus 12, reports/sdf-*.log|Unsupported delayed timing signals|
|OpenLane integration|Classic flow completes|Missing -y, adapter stalled at ABC|FAIL|OpenLane 2.3.10, reports/classic-first.log and openlane.log|No Classic signoff|
|Floorplan|Rows, pins, taps, PDN|Four floorplan DEFs|PASS|OpenROAD v2.0-17598-ga008522d8, layouts/*/flow.log|No pad frame|
|Placement|Legal placements|Four placed DEFs|PASS|Same OpenROAD, flow.log|Estimated RC at this stage|
|CTS|Buffered trees|105 baseline sinks, 9 inserted clock buffers|PASS|OpenROAD, B/flow.log, cts.def|Electrical violations below|
|Global and detailed routing|Zero final router markers|Zero for all four|PASS|OpenROAD, final logs below, route.drc|Limited router rule support|
|Parasitics|Nonempty SPEF|All four extracted|PASS|OpenRCX in OpenROAD, final.spef and final logs|Nominal interconnect|
|Nominal setup at 20 ns|Nonnegative|Four meet TT|PASS|OpenROAD STA, reports/timing.csv|10 ns and baseline SS fail|
|Nominal hold at 20 ns|Nonnegative|Baseline fails at all densities|FAIL|OpenROAD STA, routed.min.rpt|SPLIT passes|
|Three-corner replay|Setup and hold pass|Split passes, baseline fails|FAIL|OpenSTA 2.6.0, reports/*-corners.log|Fixed SPEF|
|Electrical checks|Within limits|Clock fanout above 16|FAIL|OpenROAD, final logs|2 baseline and 3 split violations at 45%|
|Supply connectivity|Both rails connected|All runs report both connected|PASS|OpenROAD PSM, final logs|No droop or EM analysis|
|Antenna|Zero violating nets|13, 16, 13 and 12 respectively|FAIL|OpenROAD, antenna.rpt and final logs|Additional repair required|
|GDSII|GDS reopens as alu|Four GDS files|PASS|KLayout Python 0.29.12, stream.log|Block layouts|
|DRC|Zero enabled markers|All four zero|PASS|KLayout 0.30.0, drc.xml and drc-summary.log|sky130A.lydrc BEOL and off-grid only|
|Magic/Netgen LVS|Unique top-level match|Four unique matches|PASS|Magic 8.3.703 and Netgen 1.5.133, compare.log and netgen.log|Independent deck disagrees|
|KLayout LVS|Matching device networks|Four mismatches|FAIL|KLayout 0.30.0, sky130.lvs, lvs.log and lvs-metrics.log|See discrepancy below|
|Density, IR drop, EM, full ERC|Qualified checks|No completed analysis|NOT EXECUTED|No log|Grid continuity only|
|PPA experiments|Compare four layouts and sweep clocks|Six result rows|PASS|OpenROAD, reports/ppa.csv|Experimental performance targets can fail|
|GitHub hosted CI|Remote run|Workflow supplied|NOT EXECUTED|.github/workflows/rtl.yml|Local simulations ran|

### Final route evidence

|Run|Final log after flow.log|Router / KLayout DRC|Antenna nets / pins|Netgen|KLayout mismatched net / device pairs|
|---|---|---|---|---|---|
|base_20_30|full.log|0 / 0|13 / 15|Unique match|52 / 10|
|base_20_45|full.log|0 / 0|16 / 18|Unique match|52 / 10|
|base_20_60|retry.log|0 / 0|13 / 16|Unique match|36 / 0|
|split_20_45|resume.log|0 / 0|12 / 12|Unique match|36 / 0|

### Unresolved LVS discrepancy

The KLayout counters are hierarchical comparison statuses from verification/lvs_metrics.py. They are not independent counts of physical shorts. The four shared mismatching cell types are dfxtp_1, dfxtp_2, dfxtp_4 and mux4_2. The first two baseline layouts also flag or4b_2. On SPLIT all 4,041 subcircuit pairs match. Sixteen device pairs have warnings, including ordinary extracted NFET versus special NFET in the reference. The reported VSS versus VNB and internal cell net differences require isolated-cell comparison, model and bulk-pin review. Some failed comparisons have no subcircuit pairing data. An absent comparison is not a pass. No device class was waived. Treat combined LVS as unresolved.
