# NanoCore RV32
### Design and Verification of a 32-bit RISC-V Processor

Two synthesizable Verilog implementations of the same **16-instruction RV32I subset**, with a SystemVerilog scoreboard, an instruction-level Python model, and reproducible Yosys synthesis. No board or RISC-V compiler is required. This is an educational subset with a custom fault interface.

![Single-cycle datapath](docs/datapath.svg)

## Run it

On Debian or Ubuntu, including Ubuntu under Windows Subsystem for Linux, extract the archive and open a terminal in the directory containing this README.

```sh
sudo apt update
sudo apt install make python3 iverilog yosys graphviz
make single               # single-cycle regression
make test                 # both RTL implementations
make gates                # RTL, generic synthesis and both netlist regressions
sh sim/mutation.sh        # after make test, expect a detected error and a PASS
```

The quick check ends with `single: 23 cases, 2210 retirements`. Scripts use paths relative to this directory. Run without Python optimization, which disables assertions. Re-running replaces generated test images, traces and reports. The two architectures share temporary files, so run the targets sequentially.

| Measured on the included tests | Single cycle | Five stages |
|---|---:|---:|
| Processor cases passed at RTL | 23/23 | 23/23 |
| Processor cases passed on generic netlist | 23/23 | 23/23 |
| Fibonacci F(10) = 55 | 55 cycles | 77 cycles |
| Six-element sum = 21 | 41 cycles | 61 cycles |
| Generic logic and storage cells | 7,725 | 8,761 |
| SKY130 HD mapped cell area, µm² | 67,125.63 | 77,708.28 |
| Worst reported setup slack at 20 ns | +6.803 ns | +7.190 ns |

Synthesis covers the CPU core, register file and debug ports. Both memories are external to this boundary. Area is the sum of library cell areas. Timing uses assumed external delays and no routed parasitics. These results establish neither a clock-speed advantage nor chip-level timing closure. OpenLane and OpenROAD were absent, so there is no physical layout.

## Explore the project

| Location | What to inspect |
|---|---|
| [Architecture](docs/architecture.md) | ISA, timing contract, hazards, limitations and walkthrough |
| [RTL](rtl) | Start with [core.v](rtl/core.v), then [pipeline.v](rtl/pipeline.v) and [nanocore.v](rtl/nanocore.v) |
| [Programs](programs) | ROM images and address-indexed listings |
| [Simulation](sim) | [Assembler and cases](sim/programs.py), [oracle](sim/model.py), [runner](sim/test.py) |
| [Testbenches](tb) | Independent module tests and instruction scoreboard |
| [Verification report](reports/verification.md) | Logs, checks, counter interpretation and waveforms |
| [Synthesis report](reports/synthesis.md) | Cell counts, warnings, corner, STA and design boundaries |
| [Interview practice](docs/interview.md) | 30 questions with answers and a live demo exercise |
| [Resume notes](docs/resume.md) | Evidence-backed wording and scope |

![Five-stage datapath](docs/stages.svg)

## Optional commands

- `make synth` writes generic netlists in build/ and Yosys schematics in docs/. `make diagrams` renders the two explanatory diagrams.
- `sudo apt install curl opensta` adds the downloader and OpenSTA where packaged. `make sky` retrieves a checksum-pinned Liberty file and performs mapping. `make timing` repeats mapping and runs OpenSTA. See the [synthesis report](reports/synthesis.md) for version and library details.
- Install GTKWave to open `gtkwave waves/pipe_sum.vcd`. Expand processor_tb and select clk, pc, stalled, flushed, valid, retire_pc and wb.
- To refresh the screenshots, use a Python virtual environment, install `playwright` with pip, then run `python -m playwright install chromium` and `make pictures`. Alternatively set CHROME to an installed Chromium executable.
- To add a case, edit the generator in sim/programs.py. Yield a unique name, instruction tuples and the expected result in RAM word zero. Use None for an expected fault. Leave room for the appended self-jump and initialize any RAM locations before loading them.

![Load-use stall and branch redirect captured from the pipelined simulation](docs/pipe_sum.png)

The [netlist snapshots](reports/netlists) match the bundled reports. Only compile files under rtl/ for RTL simulation. The snapshots reuse the same module names.
