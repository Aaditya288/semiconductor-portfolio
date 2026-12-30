# Logic synthesis and pre-layout analysis

## Boundary and method

Yosys 0.52 (git prefix fee39a3284c) was used through its command-line distribution. See the logs for the exact Yosys build string. Both runs use the same memory-facing ports, register file, synchronous reset, fault checks and retirement outputs. The imem and dmem wrappers are excluded so a fixed ROM program cannot specialize the CPU logic. No SRAM, pad, clock tree or floorplan area is included.

| Metric | core | pipeline |
|---|---:|---:|
| Yosys generic stat total | 7,733 | 8,769 |
| Generic primitives excluding 8 scope markers | 7,725 | 8,761 |
| Generic flip-flop bits | 1,024 | 1,554 |
| Inferred latches | 0 | 0 |
| Mapped stat total including metadata | 7,490 | 9,464 |
| SKY130 HD standard cells | 7,482 | 9,456 |
| Cell area sum in µm² | 67,125.6288 | 77,708.2784 |
| Largest-delay report, setup slack in ns | +6.803 | +7.190 |
| Register-to-register setup slack in ns | +10.924 | +8.733 |

Generic cells are technology-independent Boolean and storage primitives. Their count depends on tool version and optimization choices. Mapping starts separately with synth -noabc, uses dfflibmap, and sends combinational logic to ABC with a buf_2 input driver and 20 fF load. The pipeline adds 530 generic state bits and approximately 15.8% mapped cell area. A longer pipeline alone does not guarantee a shorter critical path.

| Evidence | Single cycle | Pipeline |
|---|---|---|
| Yosys top-level RTL schematic | [SVG](../docs/core.svg) | [SVG](../docs/pipeline.svg) |
| Generic statistics | [stat](core.stat) | [stat](pipeline.stat) |
| Generic logs | [log](core.yosys.log) | [log](pipeline.yosys.log) |
| Cell histogram and area | [stat](core.sky.stat) | [stat](pipeline.sky.stat) |
| Mapping logs | [log](core.sky.log) | [log](pipeline.sky.log) |
| OpenSTA paths | [report](core.sta) | [report](pipeline.sta) |

## Timing assumptions

OpenSTA 2.0.17 read the mapped Verilog and [SKY130 high-density Liberty](https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib). The corner is typical, 25 °C, 1.80 V. The [checksum](../synth/sky.sha256) pins the tested contents. If upstream changes, supply the matching file as build/sky.lib. The mapping script checks its digest before use.

The [Tcl script](../synth/timing.tcl) specifies a 20 ns ideal clock, 2 ns input and output delays, 0.1 ns input transition and 0.02 pF output load. The worst reported path in the single-cycle design runs from insn[6] to wb[31]. In the pipeline it runs from synchronous reset to a state element. Delays for actual instruction and data memories and complete feedback paths through them are not characterized. The reports cover maximum-delay setup checks at one corner. No hold closure, extracted interconnect, variation analysis, clock tree or sign-off is claimed.

## Diagnostics and design changes

- Generic synthesis produced no warning lines. Both check -assert passes completed and the post-process latch selection was empty. The 1,024 single-cycle flops correspond to 31 × 32 writable register bits plus the PC.
- An earlier indexed register-array description synthesized an unused x0 bank. OpenSTA flagged 32 unconstrained enable pins. Explicit constant x0 and generated banks for x1 through x31 removed those pins. Final OpenSTA reports two unconstrained constant outputs on core, stalled and flushed. Pipeline has no such warning.
- ABC reports nine multi-output gates in the library and warns that the network is combinational. Flip-flops are handled separately. The dfflibmap inventory lists unsupported primitive variants, but the final histograms contain only SKY130 cells and eight nonphysical $scopeinfo records. The unknown area for those metadata records has no physical contribution.
- No OpenLane or OpenROAD executable was available. No placement, routing, GDS, DRC, LVS or layout screenshots were produced. Mapped gates were analyzed with STA. The netlist regressions use generic gates only.
