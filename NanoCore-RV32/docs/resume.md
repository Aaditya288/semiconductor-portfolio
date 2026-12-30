# Resume and demo notes

Use these lines after you have run the project and can explain the work. Describe AI assistance accurately and claim only the parts you personally reproduced, reviewed or changed.

**NanoCore RV32 | Verilog, SystemVerilog, Python, Icarus Verilog, Yosys, OpenSTA**

- Implemented and compared single-cycle and five-stage processors for a 16-instruction RV32I subset, with forwarding, load-use stalls and branch flushing.
- Verified 2,210 instruction retirements per architecture across 23 directed and seeded workloads against a Python model, and repeated the regression on generic synthesized netlists.
- Mapped both CPU cores to SKY130 HD, measured a 15.8% pipeline cell-area increase and analyzed pre-layout setup paths under a 20 ns constraint.

For a two-minute demonstration, run make test, open the pipeline sum waveform, explain the hold at PC 0x44 and show the SLT mutation failure. Explain why a 61-cycle execution can lose to a 41-cycle execution and what clock-period measurement you would need to compare elapsed times.

Avoid claims of full RV32I compliance, verified silicon, a fabricated chip, physical timing closure, independent authorship of generated work or a measured frequency speedup.
