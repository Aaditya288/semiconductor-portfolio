# TinyTensor ASIC: Design and Verification of a 4×4 INT8 Systolic Array Accelerator for AI Applications

A synthesizable matrix multiplication core for a single signed INT8 tile. Sixteen processing elements keep their partial sums local while operands move across the grid. A one-MAC reference engine implements the same interface.

**Status** · RTL, generic synthesis, SKY130 HD mapping and single-corner pre-layout timing completed. LibreLane physical implementation remains unverified. No fabricated chip, routed layout or measured hardware performance.

![Registered operand paths](docs/mesh.svg)

## Results

| Same 4×4 product | Array | Serial MAC |
|---|---:|---:|
| Multipliers before gate mapping | 16 | 1 |
| Clocks from acceptance to done | 10 | 64 |
| Minimum clocks between accepted tiles | 11 | 65 |
| SKY130 HD standard-cell instances | 10,694 | 3,333 |
| Estimated cell area in µm² | 90,267.82 | 33,465.85 |
| Setup slack at 20 ns | +10.966 ns | +8.681 ns |
| Hold slack at 20 ns | +0.128 ns | +0.127 ns |

The serial-to-array compute cycle ratio is **6.4×**. The array uses **2.70× the mapped cell area** of the serial engine. Counting request capture, the maximum tile-rate ratio at equal clocks is 65/11 ≈ 5.91. Both assume all 32 input bytes are available at once. No system-level speedup is claimed.

The [technical report](docs/report.md) explains the math, timing assumptions and limitations. [Interview preparation](docs/interview.md) includes three résumé bullets, a one-minute introduction and 30 questions.

## Run on Windows with WSL 2

Use an existing WSL Linux distribution or run `wsl --install -d Debian` from Administrator PowerShell, restart if prompted and finish the Linux user setup. Extract the ZIP into Downloads. In WSL, replace the Windows account name below and adjust for any extra folder created by the extractor. Work in the Linux home directory.

```bash
cp -r "/mnt/c/Users/YOUR_NAME/Downloads/TinyTensor" ~/
cd ~/TinyTensor
sudo apt update
sudo apt install -y make python3 iverilog yosys curl
make test                 # RTL only, includes VCD traces
make gate                 # RTL, synthesis and generic netlist simulation
```

For the exact tool builds used here, on x86-64 Debian 13 with network access, use the following in the project root. The local installer checks SHA-256 digests before unpacking four Debian packages into build/tools. The sky target downloads and checks the [Liberty file](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/tree/master/flow/platforms/sky130hd/lib). If upstream content changes, restore the matching file from a prior revision. Keep the digest check.

```bash
sudo apt install -y make python3 curl ca-certificates dpkg libreadline8t64 libtcl8.6 libffi8 libstdc++6 zlib1g libbz2-1.0
bash scripts/tools.sh
export PATH="$PWD/build/tools/usr/bin:$PATH"
make sky                  # includes make gate, mapping, STA and functional cell simulation
```

Reapply the PATH line in a new shell. System versions may change counts and timing. Run from a path without spaces. Rebuilding overwrites reports in results. `make clean` clears only build, including local tools. The delivered results remain available offline. Regenerate figures with `python3 scripts/figures.py`.

## Inspect the evidence

- [Array RTL](results/tinytensor.log) and [serial RTL](results/serial_mac.log) show each case, observed latency and C00. Search for the final PASS line. The bench checks every output lane.
- [Generic array](results/tinytensor_gate.log) and [generic serial](results/serial_mac_gate.log) replay the vectors after synthesis. [Mapped array](results/tinytensor_sky.log) and [mapped serial](results/serial_mac_sky.log) use zero-delay Liberty-derived models.
- Under results, each top has a generic .v, .cells.rpt, .rtl.rpt and .yosys.log. The .sky.v, .sky.rpt and .sky.log files describe technology mapping. The .sta.rpt files show max and min paths.
- To inspect waves with a graphical WSL session, install `gtkwave` using apt and run `gtkwave results/array.vcd` or `gtkwave results/serial.vcd`. Add clk, rst, start, busy, done and c under check. In the array DUT add count, left, top and the bottom-right PE sum. Select signed decimal for individual sums. Tracing stops after random_0 to keep files small.
- [Physical design handoff](physical/README.md) documents the failed tool launch and optional next run.

## Interface

All ports use one rising-edge clock. Assert synchronous active-high rst for at least one rising edge before use. Drive start with a and b while busy is low. The acceptance edge clears the sums and captures both matrices. Inputs may then change. A request during busy is discarded, including on the completion edge. Holding start high launches again on the next idle edge.

After the final compute edge, done is high for one cycle and busy is low. Capture c while done is high. The result holds until reset or another acceptance. During computation c can contain partial products. For row i and column j the element starts at bit 8(4i+j) of a or b and bit 32(4i+j) of c. Index zero is least significant. Decode each lane separately as two’s complement.

MIT license for project sources. External tools and the downloaded SKY130 library retain their own licenses.
