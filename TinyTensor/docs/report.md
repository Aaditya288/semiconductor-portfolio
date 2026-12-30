# TinyTensor engineering report

## 1 · What the circuit computes

One command evaluates C = AB for two 4×4 integer matrices. Each of 16 outputs needs four products, so one tile needs 64 useful multiply-accumulates (MACs). This is the inner operation of a tiled dense layer. A full inference engine would also have to fetch data, handle larger reductions, add bias, rescale and apply activations.

Take the first row [2, −3, 4, 1] and first column [5, 6, −2, 7]. The first PE sees products 10, −18, −8 and 7. Its sum progresses through 10, −8, −16 and −9. This example illustrates the arithmetic. The actual simulation inputs are in [vectors.txt](../results/vectors.txt).

## 2 · From a multiply to a grid

| RTL source | First principle and implementation |
|---|---|
| [pe.v](../rtl/pe.v) | A register remembers yesterday’s sum. Each enabled edge adds the product of the current west and north bytes and registers both bytes for the next cells. Nonblocking assignments let neighbors sample the prior register values. Clear wins over step. |
| [skew.v](../rtl/skew.v) | A row and a column take different paths to their destination. Each of four row and four column shift registers starts with its lane index in zero bytes. The first column register gathers B00, B10, B20 and B30 from separated packed lanes. Right shifts introduce trailing zeros. |
| [mesh.v](../rtl/mesh.v) | Generate loops elaborate 16 physical copies. A row byte moves east and a column byte moves south. Each operand can contribute to four outputs. Each sum stays in its PE, an output-stationary dataflow. |
| [control.v](../rtl/control.v) | A busy bit separates idle from compute. A counter labels compute edges starting at zero. Comparing against 9 or 63 ends the transaction. Done is registered so it rises together with the final sum. |
| [tinytensor.v](../rtl/tinytensor.v) | The acceptance signal loads the skew registers and clears every PE on one edge. Busy advances both data paths together. Flattened wires expose all 16 results without a readout phase. |
| [serial_mac.v](../rtl/serial_mac.v) | One multiplier is reused. The counter’s upper, middle and lower pairs of bits select row, column and k. On k=3 the design writes acc plus the current product and clears acc for the next output. Writing only acc would lose the fourth product. |

## 3 · Why the timing works

![Operand schedule](schedule.svg)

Compute edge 1 has zero-based index t=0. Row i injects A[i,k] at t=i+k, then crosses j registers. Column j injects B[k,j] at t=j+k, then crosses i registers. Both reach PE(i,j) at **t=i+j+k**. For fixed i and j, k advances in order from 0 through 3. Every other cycle includes padding, so the sum is unchanged. This also explains why no local valid bits are necessary for this fixed schedule.

For PE(2,1), the first pair meets on edge 4 and the last on edge 7. For PE(3,3), the last pair meets on edge 10. In general the final zero-based index is (M−1)+(N−1)+(K−1), giving M+N+K−2 edges. The implemented dimensions are fixed.

Useful MACs per edge are 1, 3, 6, 10, 12, 12, 10, 6, 3, 1. Their sum is 64. Average useful occupancy over computation is 64/(16×10) = 40%. Including capture gives 64/(16×11) ≈ 36.4%. Zero padding simplifies control but clocks unused registers. Larger K or overlapping tiles would improve utilization and require new control logic.

## 4 · Arithmetic limits

Signed INT8 spans −128 through 127. The largest product is (−128)² = 16,384 and the smallest is −128×127 = −16,256. The signed 16-bit product is sign-extended to 32 bits before addition. A four-term sum lies in [−65,024, 65,536]. Signed 17-bit arithmetic tops out at 65,535, so **18 bits** are necessary for exact worst-case results. INT32 leaves headroom. An actual signed 32-bit overflow is unreachable through this interface. Extreme vectors expose accidental 16- or 17-bit truncation. There is no saturation or cross-tile accumulation.

## 5 · Verification evidence

The [Python model](../scripts/vectors.py) computes direct row-by-column sums using unbounded integers, independent of the hardware schedule. A line contains packed A, B, C and a case label. The [bench](../tb/check.sv) samples 1 ns after rising edges to avoid races with nonblocking assignments. Failures terminate simulation. Four-state comparisons reject unknown result bits. A 10 ns simulation clock is just a stimulus setting for zero-delay tests.

| Group | What could fail |
|---|---|
| Zero, I×B, A×I | Stale partial sums, transposition, reversed lanes |
| Maximum, minimum, cancellation, mixed signs | Wrong product width, omitted sign extension, unsigned inputs |
| 256 independent matrix pairs from Python Random(130) | Indexing and alignment over the full INT8 sampling range |
| Reset with start asserted, abort after five steps | Priority and stale in-flight state |
| Input changes, extra starts on edge 3 and final edge | Reliance on live inputs or accidental restart |
| Earliest legal relaunch and three idle edges after the last case | Pulse width, accumulator clearing, output retention |

All six runs passed 263 comparisons of entire matrices each, or 4,208 lane comparisons per run. The same 263 vectors were reused at each level. The logs record only C00 for readability. Neither formal equivalence nor exhaustive verification was performed.

## 6 · Synthesis and timing interpretation

Icarus Verilog 11.0, Python 3.12.16, Yosys 0.52 with ABC and OpenSTA 2.0.17 ran on Linux. The two synthesis branches start from RTL. Generic synthesis decomposes arithmetic into logic. SKY130 synthesis maps flip-flops and uses ABC with buffering, a buf_2 input driver, 20 fF load assumption and 20,000 ps target. The [script](../scripts/sky.sh) records the Liberty checksum. Counts exclude Yosys scope metadata.

| Resource | Array | Serial |
|---|---:|---:|
| Generic logic and register cells | 11,951 | 4,494 |
| Generic register bits | 1,064 | 808 |
| SKY130 HD instances | 10,694 | 3,333 |
| Sequential area, µm² | 21,300.43 | 18,737.97 |
| Total mapped cell area, µm² | 90,267.82 | 33,465.85 |

See the [array mapping report](../results/tinytensor.sky.rpt) and [serial mapping report](../results/serial_mac.sky.rpt). The raw totals include 19 and 1 scope records respectively. These describe hierarchy and have no physical area. ABC reports multi-output library gates and combinational networks during mapping. The mapped netlists were replayed with Liberty-derived logic models. The serial engine still pays for 256 input bits, 512 output bits and dynamic operand and write selection. The area ratio depends on this baseline.

[OpenSTA constraints](../scripts/sta.tcl) use typical process, 25 °C, 1.80 V, ideal 20 ns clock, 0.1 ns input transition, input delays 0.2 to 2 ns, output delays −0.2 to 2 ns and 0.02 pF output loads. The [array](../results/tinytensor.sta.rpt) worst setup path is register to register. The [serial](../results/serial_mac.sta.rpt) worst setup path starts at synchronous reset. Both worst hold paths end at outputs. Slack is the margin under these assumptions. Clock uncertainty, routed parasitics, actual clock skew, variation and other corners are absent. These numbers cannot establish maximum frequency, die area or signoff.

## 7 · Scope and next experiment

This interface exchanges 768 data bits per tile plus five control signals. Feeding it from narrow memory could dominate run time. The next experiment would add a buffered narrow bus to both engines, then measure complete tile time including data movement. A second experiment could gate invalid work and compare switching activity. Neither change is implemented. No power estimate, FPGA test, GDS or silicon measurement is claimed.
