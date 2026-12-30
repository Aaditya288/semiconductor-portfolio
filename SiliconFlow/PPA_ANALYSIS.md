# PPA experiments

The strongest measured candidate for a client accepting two cycles of latency is **SPLIT at 20 ns and 45% target utilization**. It is the only tested architecture with positive extracted setup and hold slack in the three 20 ns library replays. For a one-cycle interface none of the baselines meets both checks. Every layout still has open physical issues.

|Run at 50 MHz|OpenROAD area µm²|Die side µm|Actual utilization|Wire µm|Vias|Setup ns|Hold ns|Power mW|
|---|---:|---:|---:|---:|---:|---:|---:|---:|
|Base 30%|34,289|371.100|29%|155,430|32,081|8.2348|−0.1118|18.5|
|Base 45%|33,237|307.405|42%|139,373|32,382|7.9632|−0.1770|18.0|
|Base 60%|32,599|269.435|55%|128,373|33,008|8.5916|−0.0885|17.3|
|Split 45%|34,145|312.070|42%|126,579|31,390|9.4666|0.1655|14.1|

The area is the rounded reported design area. Yosys mapped areas before physical optimization are 36,143.4144 and 37,343.3152 µm². The 45% baseline uses a 282.90 × 280.16 µm snapped core (79,257.264 µm²). The target is based on synthesis area. Changes during repair and resizing explain much of the shift in achieved utilization.

### Frequency control

The 45% baseline uses one routed netlist and one SPEF for all three constraints. The initial separate implementation attempts at 10 and 40 ns stopped before routing. This fixed-geometry experiment measures the timing budget directly.

|Period|Target|Worst setup ns|Setup TNS ns|Bad setup endpoints|Worst hold ns|Power mW|
|---|---:|---:|---:|---:|---:|---:|
|40 ns|25 MHz|27.9632|0|0|−0.1770|8.99|
|20 ns|50 MHz|7.9632|0|0|−0.1770|18.0|
|10 ns|100 MHz|−2.0368|−13.7404|14|−0.1770|36.0|

The 100 MHz estimate assumes activity at an infeasible operating point. All three have one failing hold endpoint.

### Density and implementation

The first global routes used 24.87%, 32.20% and 37.51% of available routing resources at 30%, 45% and 60% target utilization. All reported zero total overflow. A smaller core shortened detailed wire length here while increasing vias. Local pin access and antenna limits still require inspection. Density targets tracked utilization by +12 percentage points. The 30% and 60% early implementations inserted antenna diodes, while the recovered 45% implementations used different restarts. This limits causal conclusions. The four completed routes have zero router markers and zero markers under the enabled KLayout deck. See reports/ppa.csv for both LVS results, cell counts, die areas and power components.

### Architecture and power

The split pipeline adds 84 mapped registers, 908 µm² of final design area and one cycle of latency at equal peak throughput. At 50 MHz its total estimate is about 22% lower than the 45% baseline for this stimulus. This is a workload-specific comparison. Neither design gates inactive operands. A plausible next test is to hold multiplier operands stable for non-MUL requests and remeasure with an identical transaction sequence.

OpenROAD report_power uses typical 1.80 V, 25 °C Liberty data and nominal extracted parasitics. read_vcd imports top-level activity from the RTL testbench. For the period sweep scripts/sweep.sh scales VCD timestamps in proportion to the requested period, keeping transitions per cycle fixed. The baseline at 50 MHz reports 5.69 mW internal, 12.3 mW switching and 14.2 nW leakage. SPLIT reports 4.86 mW internal, 9.27 mW switching and 15.0 nW leakage. Internal activity is propagated from the interface. Glitches, IR drop, package losses and real workloads may change the estimates. No chip was measured.
