# SoCLink
## Design and Verification of an AXI4-Lite to APB Bridge with Memory-Mapped Peripherals

A 32-bit, single-clock SystemVerilog subsystem. Two independent write buffers pair address and data, a third captures reads, and one APB4 controller serializes access to four register pages. The example host adapter is optional.

**Measured release results** · 3,000 randomized bank transactions across three regressions · 6 injected faults detected · 0 inferred latches · 3,530 generic logic and storage cells after excluding metadata.

[Design and registers](docs/design.md) · [Verification](reports/verification.md) · [Synthesis](reports/synthesis.md) · [Start learning](docs/guide.md) · [Interview practice](docs/interview.md)

```mermaid
flowchart TD
  H["Optional request adapter"] --> AX["AXI4-Lite slave"]
  AX --> A["AW buffer"]
  AX --> D["W buffer"]
  AX --> R["AR buffer"]
  A --> C["Arbiter and APB controller"]
  D --> C
  R --> C
  C --> G["GPIO"]
  C --> T["Timer"]
  C --> U["UART"]
  C --> B["16-word bank"]
  G --> M["Return mux"]
  T --> M
  U --> M
  B --> M
  M --> C
  C --> Q["B and R response registers"]
  Q --> AX
```

### Reproduce on Windows

Use Ubuntu under WSL 2. From an administrator PowerShell session on a supported Windows system run `wsl --install -d Ubuntu` if needed, restart if prompted and finish the Linux account setup. In Ubuntu, assuming the ZIP is in your Windows Downloads folder, substitute your actual Windows profile directory below.

```bash
sudo apt update
sudo apt install -y make gcc python3 unzip iverilog yosys graphviz verilator gtkwave
mkdir -p ~/soclab && cd ~/soclab
unzip "/mnt/c/Users/YOUR_NAME/Downloads/SoCLink.zip"
cd SoCLink
make all
make lint mutations
gtkwave results/system.vcd
```

Run in the Linux filesystem. No FPGA, proprietary simulator, PDK or Python packages are needed. The release ran under Linux. The Windows setup itself remains untested. Use the versions in the reports when comparing exact results.

| Command | Output |
|---|---|
| `make sim` | Three seeded regressions, adapter test, two VCDs, timing SVG |
| `make synth` | Yosys log, statistics, latch check, two DOT and SVG schematics |
| `make demo` | Host C syntax check only |
| `make lint` | Verilator default lint for both top modules |
| `make mutations` | Six isolated negative controls |
| `make clean` | Deletes generated evidence and build products. Markdown reports remain release snapshots |

The Makefile exits on a failed command. Inspect the last run before overwriting the bundled evidence. For a custom run, after `make sim`, use `vvp build/system +seed=123`. This binary uses seven waits. The bundled system trace uses two.

### Follow one transfer

![AXI and APB timing from the first 400 ns](results/timing.svg)

AW transfers at 45 ns, W at 105 ns. Setup starts after 115 ns. Access stalls at 135 and 145 ns and completes at 155 ns. B transfers at 215 ns. The read address follows at 225 ns, the APB read completes at 275 ns and R transfers at 365 ns. The plot shows digital levels, treating unknowns before reset as low. The VCD preserves four-state values.

### Repository

- `rtl/` contains the standalone bridge, four targets, subsystem and adapter.
- `tb/` contains the two self-checking testbenches.
- `scripts/` drives regression, negative controls, timing extraction and synthesis.
- `sw/` contains an example of volatile MMIO access.
- `results/` holds traces and schematics. Open large SVG files in a browser and zoom.
- `reports/` contains tool logs and analysis. `docs/` contains the interface contract and study material.

### Troubleshooting

| Symptom | Action |
|---|---|
| Bash reports a stray carriage return | Extract in Ubuntu or use Git with LF endings. Run from the directory containing Makefile. |
| Unknown SystemVerilog syntax | Check `iverilog -V` and use the supplied `-g2012` invocation. The reference simulator is Icarus 12. |
| Missing ABC or dot | Install the distribution's Yosys dependencies including berkeley-abc and Graphviz. Check `yosys -V` and `dot -V`. |
| GTKWave cannot open display | Use WSLg or open the VCD using a desktop waveform viewer. Simulation is headless. |
| A test times out | Inspect the last PASS in reports/simulation.log. Check missing AW or W, response READY and bank PREADY in system_tb.dut. |
| Cell counts vary | Check Yosys and ABC versions, flattening and WAITS. Generic optimization can change between releases. |

The release demonstrates simulation and generic synthesis. Formal proof, protocol certification, CPU execution, technology mapping and physical signoff are outside the measured results.
