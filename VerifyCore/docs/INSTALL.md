# Reproduction on Linux or WSL 2

Use a Debian 13 x86-64 shell. On Windows install WSL with Debian, then extract the ZIP under your Linux home directory. Run from VerifyCore. The baseline uses the Python standard library. GTKWave is optional.

    sudo apt update
    sudo apt install make g++ iverilog yosys python3-venv curl ca-certificates gtkwave
    make regression
    make synth
    make formal

The full run uses Accellera 1800.2-2020.3.1, Verilator and Z3. The package download requires internet. The script checks the archive digest before extraction. Accellera sources are external.

    python3 -m venv .venv
    source .venv/bin/activate
    pip install verilator==5.54.0 z3-solver==5.5.0.0
    bash scripts/get_uvm.sh
    export UVM_HOME="$PWD/build/1800.2-2020.3.1"
    make audit

Run make uvm independently with those environment variables. For a compatible system Verilator set VERILATOR=verilator on the make command. The tested wrapper is verilator-cli. CPU and RAM demands come mainly from C++ compilation. Reduce -j 4 in scripts/uvm.sh on limited machines.

## Troubleshooting

- Missing iverilog or vvp means the iverilog package is absent from PATH. Use version 12 for the packed transaction reader.
- Unknown chformal -lower means your Yosys is older than the tested flow. Use 0.52 with matching ABC. This project invokes SAT directly and needs no sby.
- If randomization fails, run z3 -version in the same shell. For a missing uvm_pkg.sv check that UVM_HOME contains src, then inspect results/smoke_build.log.
- Run make sim SEEDS="17 73 2027 99" to extend the suite. A smaller seed list may leave bins open and deliberately return nonzero. Replay a case with its entire seed list because RAM persists across cases. The simulator stops at the first failing sample.
- Open results/dma.vcd in GTKWave. Add clk, rst, state, addr, payload, ready, valid, wr, left, done and irq. The full trace is overwritten each run. Time unit in the Icarus source is 1 ns with 1 ps precision. UVM logs use simulator ticks.
- Reports are a snapshot. make audit regenerates the status page only after successful prerequisites. After a failed rerun consult the failing command log instead of the older page.
