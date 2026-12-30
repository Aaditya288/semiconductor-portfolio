# VerifyCore

**SystemVerilog and UVM-Based Functional Verification of a DMA Controller**

A single-channel 32-bit DMA, two executable verification environments and a bounded safety audit. The included evidence was generated locally on Linux. No hardware or commercial simulator is required.

[Engineering audit](VERIFICATION_STATUS.md) · [Installation](docs/INSTALL.md) · [Learning guide](docs/VerifyCore-Guide.md) · [Verification plan](docs/PLAN.md) · [Architecture and timing](docs/ARCHITECTURE.md)

## Reproduce

With Python 3, GNU Make and Icarus Verilog 12 installed, run from this directory.

    make regression
    gtkwave results/dma.vcd

The first command runs all baseline scenarios, checks final memory and then reruns isolated faulty variants. The viewer is optional. For the full local audit follow [setup](docs/INSTALL.md) and run make audit. The GitHub Actions workflow is supplied for a future push. Hosted execution remains untested.

## Results from the included run

Gate | Result | Evidence
---|---|---
Icarus 12 + Python 3.12 | 29 directed and 150 seeded cases passed, zero failed | [Case log](results/clean.log)
Accellera 1800.2-2020.3.1 + Verilator 5.054 | One UVM test passed, 12 copies, bound SVA enabled, two DPI-related warnings | [Smoke](results/smoke.log)
Functional coverage | 42 of 42 Python bins, 6 of 6 separate UVM subscriber bins | [Counts](reports/coverage.json)
Mutations | Seven expected detector failures reproduced | [Matrix](reports/bugs.md)
Yosys 0.52 SAT | 12-step safety query passed, separate write/IRQ witness reached | [Assumptions](formal/README.md)
Yosys synthesis | 1,703 generic cells, zero reported structural problems, no synthesis warnings found | [Log](reports/synth.log)

The clean functional total is 180 tests with zero failures. UVM commands are nested transactions. Intentional failures, earlier debug runs, formal and build gates are excluded. The two warnings come from UVM_NO_DPI and skipped component-name validation. No missing dependency blocked the local audit. The earlier failing monitor is explained in the [debug notebook](docs/DEBUG.md).

## What is verified

The port accepts one 32-bit word on valid and ready. Reads return data on that edge. Transfer length is 1–64 words in a 4 KiB window. Both endpoints must be word aligned and disjoint. One staging register decouples a read from a stalled write. Reset aborts pending work without rolling back committed writes.

The clean source is rtl/dma.sv. The open regression uses tests/cases.py, verification/model.py, verification/bus.sv and verification/tb.sv. UVM is implemented in uvm/top.sv. Bound properties are in verification/properties.sv. Mutants are reproducible from tests/mutations.py. Verification scripts compile only explicitly selected sources.

### Reading coverage

The Python tracker combines validated command categories from the oracle with SV monitor events. Counts are published after the cycle checks and final memory comparison pass. Size bins mean 1, 2–63 and 64. Source and destination bins use the starting address divided by 1024. Alignment uses a bit mask with source at bit 0 and destination at bit 1. State and reset use idle 0, read 1 and write 2. State counts record idle samples and accepted beats. Reset counts record the interrupted state with initial reset classified idle.

The interrupt bin counts pulse samples. Cross bins pair completed size with enable. Stall bins pair read 0 or write 1 with zero, one, two through seven or eight-plus denied samples before acceptance. Error bins classify rejected commands by first reason. The UVM subscriber uses explicit counters for three sizes crossed with observed IRQ. No native covergroup, code coverage or assertion coverage percentage is claimed.

### Boundaries

Custom single-clock interface. No AMBA compliance, channels beyond one, arbitration, bursts, outstanding reads, memory faults, timeout, cache coherency, byte enables, scatter/gather or physical implementation. Infinite backpressure may prevent completion. UVM covers legal copies with periodic stalls. Icarus provides deeper negative testing using immediate procedural assertions. SAT checks selected safety properties over a finite window. The checks do not establish unrestricted correctness.

## Study and present

- [Seven-day plan and worked transfer](docs/VerifyCore-Guide.md)
- [50 interview questions with answers](docs/INTERVIEW.md)
- [Evidence-based resume wording](docs/RESUME.md)
