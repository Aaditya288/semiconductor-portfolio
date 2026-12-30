# Generic synthesis report

Yosys 0.52 with ABC, top soclink, default WAITS=2. Run `make synth`. The hierarchy step removes the unused adapter. The flow lowers processes, optimizes RTL, checks structure, tests for latches, draws hierarchical schematics, synthesizes a flattened generic netlist and runs a second structural check.

| Metric | Observed |
|---|---:|
| Total entries in Yosys stat | 3,535 |
| Scope metadata ($scopeinfo) | 5 |
| Generic hardware cells | 3,530 |
| Flip-flops with enable | 910 |
| Other flip-flops | 12 |
| Combinational cells | 2,608 |
| Inferred latches after process lowering and optimization | 0 |
| Remaining memories | 0 |
| Unique warnings | 1 |

The hardware count subtracts scope markers. Storage is 900 + 10 enabled flops and 10 + 2 other flops. The bank alone stores 512 bits. Counts depend on optimization and tool version. These are generic primitives, with no measured die area or timing.

**Warning analysis.** Yosys reported replacing the words array with registers twice, once per elaboration context. Parallel asynchronous clear of all 16 words and combinational readback favor flip-flops and a mux. This matches the reset contract. A larger bank would merit a memory macro, a different reset strategy and possibly additional read latency.

**Latch check.** The select command counts $dlatch, $adlatch and $dlatchsr and fails if any remain. The report shows zero objects. Both check passes completed. Verilator default lint was a separate check.

[Raw statistics](stat.txt) · [Latch query](latches.txt) · [Full log](yosys.log) · [Subsystem schematic](../results/subsystem.svg) · [Bridge schematic](../results/bridge.svg)

SKY130 mapping, floorplanning, placement, routing, STA, power analysis, DRC and LVS were unexecuted. The 10 ns simulation clock is a stimulus choice. No frequency is guaranteed.
