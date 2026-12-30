# Verification results

Icarus Verilog 12.0 compiled the synthesizable Verilog and SystemVerilog testbenches with -g2012. Python 3.12 generated programs and expected traces. Each implementation passed 23 CPU cases and 2,210 successful retirements. The same cases passed again with generic flattened netlists replacing the cores. No delays or SKY130 simulation models were applied.

| Run | Evidence |
|---|---|
| RTL | [Single](single.log) · [Pipeline](pipe.log) |
| Generic netlist | [Single](net_single.log) · [Pipeline](net_pipe.log) |
| Deliberately broken SLT | [Expected rejection](mutation.log) |

## Checks

- Ten standalone benches cover ALU, decoder, immediate, control, branch unit, execute, PC, register file, ROM and RAM. The same shared benches run under both RTL builds.
- The Python interpreter decodes machine words separately from the assembler. It generates PC, encoding, next PC, write enable and write data for each successful instruction. The testbench compares these fields in order. Destination identity follows from the instruction. It checks every store against a separate ordered address/data stream and reads back the updated RAM word after the edge.
- The bench asserts reset at startup and again after two execution clocks, then starts accounting. It rejects unknown control bits, extra events, wrong fault PCs and timeouts. RTL tests additionally check all register values after reset and at termination. Flattened netlists omit hierarchical register checks.
- Fibonacci and sum have independent known answers. Edges also checks selected reference registers directly. The Python model and assembler were developed together, so common mistakes remain possible. There is no external ISA conformance claim.
- A negative test changes signed SLT to unsigned in a temporary copy. The checker caught zero instead of one on instruction index 5 at PC 0x14. The FATAL in mutation.log is intentional.

## Workloads

| Case | Retired | Single clocks | Pipeline clocks | Stalls | Redirects |
|---|---:|---:|---:|---:|---:|
| fibonacci | 55 | 55 | 77 | 0 | 10 |
| sum | 41 | 41 | 61 | 6 | 6 |
| edges | 18 | 18 | 23 | 1 | 1 |
| flow | 10 | 10 | 22 | 0 | 5 |
| bypass | 12 | 12 | 22 | 2 | 3 |

The five successful directed cases cover F(10), the sum of [7, −3, 12, 0, 9, −4], signed overflow, logical shifts by a masked count, writes to x0, negative offsets, taken and untaken branches, link registers, JALR bit clearing, forwarding priority and wrong-path suppression. Eight fault cases exercise an illegal word, unsupported SRA, a misaligned jump, misaligned and out-of-range loads and stores, and an out-of-range fetch. Ten deterministic mixed programs use seeds 0 through 9. These are directed and randomized checks, without exhaustive coverage or formal proof.

The endpoint includes the first retirement of the terminal self-jump. The redirect counter includes its EX event, but its two lost slots are beyond the measurement window. Fibonacci requires 55 + 4 fill/drain clocks + 9 × 2 lost slots = 77. Sum requires 41 + 4 + 6 load stalls + 5 × 2 = 61. The corresponding pipeline CPIs are 1.40 and 1.49. At the same clock period the single-cycle design wins on these programs. Simulation uses a nominal 10 ns clock solely for event scheduling.

## Waveform observations

The PNGs are Chromium screenshots of the included VCD viewer script. The raw VCDs for all 13 directed cases per implementation are in [waves](../waves). Sample just before a rising edge and ignore inactive buses.

![End of Fibonacci](../docs/single_fibonacci.png)

At 575–585 ns the store presents address zero and wdata 0x37. The 585 ns edge commits decimal 55. Earlier the final BNE chooses 0x20 because the counter has reached zero.

![Pipeline hazards](../docs/pipe_sum.png)

The 215–225 ns stall holds fetch PC 0x44. The empty retirement slot follows downstream. The redirect observed at 255–265 ns sends fetch back to 0x3c. Follow valid when reading the retirement stream.
