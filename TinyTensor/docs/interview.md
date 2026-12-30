# Internship preparation

Use the bullets after you have reproduced the work and can explain your contribution. Describe AI assistance accurately if asked. Keep “pre-layout” in any timing claim.

## Three résumé bullets

- Implemented a synthesizable 4×4 output-stationary systolic array in Verilog with 16 signed INT8 MACs, INT32 accumulation and a 10-cycle compute latency versus 64 cycles for a serial baseline.
- Verified both designs with a Python golden model and self-checking SystemVerilog testbench across 263 matrices, including 256 randomized pairs, and replayed the regression on generic and SKY130-mapped netlists.
- Mapped both cores to SKY130 HD with Yosys and ABC, compared estimated cell area, and evaluated pre-layout timing in OpenSTA with +10.966 ns array setup slack at a 20 ns typical-corner constraint.

## A one-minute introduction

“TinyTensor is a small matrix multiplier that explores how much extra hardware is worth spending on parallel computation. A four-by-four matrix product needs 64 multiply-accumulates. My serial baseline performs one per clock. The array has 16 processing elements. Each keeps one output sum while row values move right and column values move down. Delaying each input lane aligns matching values. The array finishes in ten compute clocks because the data takes time to cross the grid. I checked both designs against Python using 263 matrix pairs, then repeated those tests on synthesized netlists. SKY130 mapping estimated about 2.7 times the cell area for the array. The main limitation is feeding all the inputs at once. I would next add a narrow memory interface and measure the effect on total latency. Timing is pre-layout, and physical implementation is still open.”

## 30 interview questions and answers

### Datapath

1. **What operation is accelerated?** A dense 4×4 integer matrix product. Each output is a row-column dot product. There is no activation or quantization stage.
2. **Why call it systolic?** Registered neighbors pass operands in lockstep on clock edges. The design reuses each byte along one row or column.
3. **What stays stationary?** Each PE stores the partial sum for one fixed output coordinate until the next load or reset.
4. **Why skew the inputs?** The row and column routes have different lengths. Lane delays equalize arrival times for the same k. Without skew, PE(0,1) would see A00 alongside B11 on the second edge.
5. **When does PE(3,2) first work?** On compute edge 6, since 3+2+0+1=6. Its final product arrives on edge 9.
6. **Why ten cycles instead of four?** The last pair needs three row delays, three column hops and four reduction positions. The final edge is 3+3+4=10.
7. **Why not a 16× latency gain?** Fill and drain limit average useful work to 6.4 MACs per compute clock. The peak useful count here is 12.
8. **Does the design sustain one matrix every ten clocks?** No. Capture requires a separate edge. The shortest start-to-start interval is 11 clocks.
9. **What is the minimum safe accumulator width?** Eighteen signed bits. Four products of −128 by −128 sum to 65,536, one above the signed 17-bit maximum.
10. **Why extend the sign bit?** Extending −1 with zeros would turn a 16-bit negative product into +65,535. Copying bit 15 into all higher bits preserves its value.

### RTL and protocol

11. **What does a generate loop do?** It elaborates repeated hardware before simulation or synthesis. The loop in mesh creates 16 simultaneous PE instances.
12. **Why use nonblocking assignments?** Every PE must consume the operands present before the edge. Scheduled register updates prevent a value crossing multiple cells on one edge.
13. **How is B indexed?** B[k,j] is the byte starting at bit 8(4k+j). The skew logic gathers four bytes of one column into each shift register.
14. **Can the host change A and B while busy?** Yes. The array stores them in shift registers and the serial engine snapshots both matrices.
15. **What happens if start and reset coincide?** Synchronous reset wins on that edge. Busy, done and sums clear. If start remains high on release, a fresh command can launch.
16. **What if start pulses on the final compute edge?** Busy was high before that edge, so the pulse is ignored. Drive start through the following edge to launch again.
17. **Why write next_sum in the serial engine?** The accumulator register still holds three products on the fourth edge. The combinational sum includes the fourth.
18. **What does the serial counter encode?** Its six bits are three two-bit fields for i, j and k. The lowest field changes fastest, so four successive products share one output.
19. **Can c be sampled while busy?** It is electrically visible but generally incomplete. The contract guarantees a complete tile when done is asserted.
20. **How would a stall change the design?** Freeze every PE, shift lane and counter on the same enable. Stopping one path alone misaligns the k indices.

### Verification and implementation

21. **How is the reference independent?** Python directly evaluates the mathematical sum using unbounded integers. It never simulates skew or register movement.
22. **Why test identity on both sides?** Left identity should return B and right identity should return A. A mistaken transpose or swapped operand path is easier to isolate.
23. **Did you test INT32 overflow?** It cannot occur in this four-term operation. The boundary tests exercise product sign extension and sums beyond narrower signed widths.
24. **How would you debug a single wrong output?** Decode the failing lane as i=lane/4 rounded down and j=lane modulo 4. Inspect west, north and sum for edges i+j+1 through i+j+4 in the VCD.
25. **Do passing netlist tests prove equivalence?** No. They establish agreement on the selected vectors. Formal sequential equivalence would cover additional legal input histories.
26. **Why use both generic and technology mapping?** Generic synthesis reveals logic structure. Technology mapping selects named library cells with characterized area and delay.
27. **Why is the serial area substantial?** It still stores wide inputs and outputs. Dynamic indexing also requires multiplexers and write selection.
28. **How do setup and hold differ?** Setup checks arrival before the capture edge with enough margin. Hold checks that the old value remains stable long enough after an edge. Slowing the clock generally cannot repair same-edge hold failures.
29. **Can you quote a maximum clock rate?** No. A positive setup margin at one typical pre-layout constraint excludes routed wire delays, clock-tree effects and other corners. A frequency claim needs further characterization.
30. **What would you do before claiming physical completion?** Run floorplanning, placement, clock-tree synthesis and routing. Check extracted multi-corner timing, DRC, LVS and antenna reports, then inspect the actual layout and archive the verified outputs.

## Eight-hour preparation plan

| Time | Deliverable to produce yourself |
|---|---|
| 0–1 h | Run make test and manually calculate one signed dot product. |
| 1–2 h | Draw four PE connections and trace PE(2,1) on paper. |
| 2–3 h | Open the VCD, locate reset and done and count edges. |
| 3–4 h | In a scratch copy, remove a lane delay or change a signed declaration. Explain the first failure, then restore and retest. |
| 4–5 h | Run make gate and find the 16 multipliers in the pre-mapping report. |
| 5–6 h | Run make sky or inspect the archived reports. Trace the worst setup path. |
| 6–7 h | Answer the questions aloud and explain why 6.4 and 5.91 differ. |
| 7–8 h | Review the repository, publish under your account when ready and add only claims you can defend. |
