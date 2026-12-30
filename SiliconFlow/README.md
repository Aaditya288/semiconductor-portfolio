# SiliconFlow
## End-to-end RTL-to-GDSII ASIC physical design and PPA optimization using SKY130

A 32-bit registered ALU, two pipeline architectures and four physical implementations. The repository contains real GDSII, extracted parasitics, functional regressions and the unsuccessful checks. **Research implementation only. Physical signoff remains open.**

![SPLIT routed GDS, KLayout view](layouts/split_20_45/chip.png)

### Start here

1. Read [the audit](VERIFICATION_STATUS.md) and [limitations](KNOWN_LIMITATIONS.md) before citing any results. Run `make audit` in a pristine copy to verify the evidence bundle. This validates files and selected recorded checks. It does not certify the circuit.
2. Follow [installation](INSTALLATION.md) and run `make test`. The testbench compares 14,100 cycles per architecture against a Python queue. Open results/base.vcd in GTKWave.
3. Explore [architecture](ARCHITECTURE.md), [physical implementation](PHYSICAL_DESIGN_FLOW.md), [timing](TIMING_ANALYSIS.md) and [PPA](PPA_ANALYSIS.md). Commands and restart procedures are in [physical_design](physical_design/README.md).
4. Use [the report index](docs/REPORTS.md) and [debug diary](docs/DEBUGGING.md) to trace each result. Follow the [14-day guide](LEARNING_GUIDE.md) before using the [75-question interview guide](INTERVIEW_GUIDE.md).

### What changed with the extra stage?

The one-cycle baseline failed hold at all three target utilizations. At 20 ns and 45% target utilization, splitting the multiplier raised worst nominal hold slack from −0.1770 to +0.1655 ns. Total estimated power fell from 18.0 to 14.1 mW for the tested activity. The extra stage adds a cycle of latency. Both accept one operation each clock. See [comparison data](reports/ppa.csv).

![Stage timing](reports/slack.png)

### Inspect the evidence

Open [baseline GDS](layouts/base_20_45/alu.gds) or [split GDS](layouts/split_20_45/alu.gds) in KLayout and expand the hierarchy. The two files share the top name alu. Open them in separate views. The other density points are in layouts/base_20_30 and layouts/base_20_60.

|Split design|View|
|---|---|
|Power distribution|[Upper metals](layouts/split_20_45/pdn.png)|
|Clock distribution|[Clock-only DEF geometry](layouts/split_20_45/clock.png)|
|Routed signals|[Metal detail](layouts/split_20_45/metal.png)|
|Standard cells|[Rows](layouts/split_20_45/rows.png) and [cell detail](layouts/split_20_45/cell.png)|

These are headless KLayout renders. The clock view isolates routed DEF nets by name and emphasizes line widths for readability. The other views use streamed GDS geometry. The first implementation route uses Yosys, OpenROAD, KLayout, Magic and Netgen directly. The independent OpenLane Classic integration stopped during synthesis.
