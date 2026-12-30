# Semiconductor Engineering Portfolio
Five digital IC design and verification learning projects, organized for reproducible study. Each project keeps its original RTL, testbench, scripts, documentation, and packaged evidence.

| Project | Focus | Run RTL simulation | Packaged evidence |
| --- | --- | --- | --- |
| [TinyTensor](TinyTensor/) | INT8 systolic accelerator | `make -C TinyTensor test` | 263 matrix cases at RTL and gate level; physical implementation incomplete |
| [NanoCore RV32](NanoCore-RV32/) | Single-cycle and pipelined CPU | `make -C NanoCore-RV32 test` | 23 CPU cases per core at RTL and generic netlist level; no full layout |
| [SoCLink](SoCLink/) | AXI4-Lite to APB bridge | `make -C SoCLink sim` | Directed tests and 3,000 randomized operations passed; no full CPU integration |
| [VerifyCore](VerifyCore/) | DMA controller and functional verification | `make -C VerifyCore sim` | 179 Icarus scenarios and 1 UVM smoke test; bounded formal check only |
| [SiliconFlow](SiliconFlow/) | SKY130 ASIC physical design | `make -C SiliconFlow test` | RTL and mapped simulation passed; four routed layouts; signoff not achieved |

## Reproduction
Use Linux or WSL Ubuntu. Install Python 3, GNU make, Icarus Verilog, Yosys and Graphviz for basic flows. Check individual READMEs for exact versions and additional dependencies before running scripts. Full physical implementation requires a compatible SKY130 PDK and OpenROAD/OpenLane, Magic, Netgen and KLayout setup; UVM requires its documented simulator and Accellera library. Run each command from a disposable clone because simulation can regenerate reports.

The logs and metrics here come from the original project build environments. They were inspected, not rerun on this portfolio preparation machine. AI tools assisted in generating the learning materials and implementations; independently reproduce results and document your own changes before making authorship or hands-on experience claims.

## Verification notes
- [TinyTensor README](TinyTensor/README.md)
- [NanoCore verification](NanoCore-RV32/reports/verification.md)
- [SoCLink verification](SoCLink/reports/verification.md)
- [VerifyCore audit](VerifyCore/VERIFICATION_STATUS.md)
- [SiliconFlow audit](SiliconFlow/VERIFICATION_STATUS.md)

SiliconFlow has unresolved timing, antenna, electrical and LVS discrepancies. No tapeout, signoff or hardware-validation claim is made.
