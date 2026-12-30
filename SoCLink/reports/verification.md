# Verification report

Run `make sim mutations` from the root. The reference runs used Icarus Verilog 12.0 and vvp. The testbenches use SystemVerilog tasks, immediate assertions, fatal diagnostics and watchdogs. See [simulation.log](simulation.log), [mutations.log](mutations.log) and [lint.log](lint.log).

| Test or activity | Status | Evidence or boundary |
|---|---|---|
| AW before W, W before AW, same edge | PASS | Delays and poisoned payload after acceptance |
| Concurrent read/write and incomplete write bypass | PASS | Tie reads new value, partial write reads old value |
| Stalled B and R, next write held valid | PASS | Payload stability and occupied slot assertions |
| APB phases, strobes, PPROT and waits | PASS | Rising-edge monitor, 0, 2 and 7 waits |
| Bank masks and random reference checks | PASS | 16 masks, 1,000 operations per run and 16 final reads |
| Invalid, misaligned, read-only and reserved accesses | PASS | DECERR, SLVERR and zero error data |
| Reset during transfer | PASS | AW only, W only, APB access, held B and R |
| GPIO input, masked output and direction | PASS | Direct pin and bus readback checks |
| One-shot and periodic interrupts | PASS | First expiry timing, clear and retrigger |
| UART | PASS | Divisors 4, 8 and 16, 8N1 bit checks, loopback, busy, empty, invalid divisor, framing and overrun |
| Request adapter to RTL subsystem | PASS | Seven synthetic host requests including two faults |
| Negative controls | PASS | Six expected assertion or scoreboard failures in isolated copies |
| Default Verilator lint | PASS | Subsystem and adapter, separate tops |
| Host C syntax | PASS | GCC C11 syntax only |
| Final regression failures | 0 FAILED | No unresolved failure in these runs |
| RISC-V core, firmware execution, board | UNEXECUTED | Host driven by testbench |
| UART jitter and independent baud drift | UNEXECUTED | Shared-clock loopback and forced low input only |
| Formal proof, commercial VIP, UVM, coverage collection | UNEXECUTED | No compliance or coverage percentage claimed |

## Counters

| WAITS | Seed | Completed AXI writes | Completed AXI reads | APB completions | Wait clocks |
|---:|---:|---:|---:|---:|---:|
| 2 | 731 | 554 | 562 | 1114 | 2134 |
| 0 | 109 | 561 | 555 | 1114 | 0 |
| 7 | 9021 | 570 | 546 | 1114 | 7469 |

The system runs completed 3,348 AXI responses, including directed traffic and 3,000 randomized operations. The seven adapter operations are separate. Four DECERRs per run bypass APB. Two completed APB operations per run lose their pending AXI responses during intentional reset. This explains the net difference of two per run. Wait clocks also include the aborted access if sampled during a stall.

## What is checked

The driver changes inputs on falling edges. The passive monitor snapshots accepted AXI payloads, compares them against each APB transfer and tracks outstanding slots, phase transitions, stable stalls, one-hot selection and completion counts. The bank scoreboard updates individual byte slices after a successful write response. Reads compare all 32 bits and the response using four-state comparisons. Randomization covers bank index, data, read/write choice, mask, skew and response delay. Directed tests handle the side-effect registers. A final sweep checks every bank word. Random bank requests run sequentially. Concurrency is directed.

The default trace is [system.vcd](../results/system.vcd). For handshakes, add clk, awvalid, awready, wvalid, wready, bvalid, bready and the dut APB wires. For UART, add tx, rx, dut.uart.phase and dut.uart.valid. See [adapter.vcd](../results/adapter.vcd) for req, accept, done and fault.

Mutation tests compile independent temporary copies with one deliberate defect each. Each must exit nonzero with the expected diagnostic. They check sensitivity to selected bugs. A pass cannot establish absence of other bugs.
