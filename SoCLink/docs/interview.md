# 50 technical interview questions with answers

## AXI4-Lite

1. **Why use a bridge?** The host exposes independent AXI channels. Each peripheral only needs a selected, two-phase APB transfer. The bridge handles buffering and sequencing centrally.
2. **Name the five channels.** AW carries write address, W carries data and byte enables, B returns write status, AR carries read address and R returns data and status.
3. **When does a channel transfer?** On a rising edge with VALID and READY both high. The receiver captures the payload on that edge.
4. **Can W precede AW?** Yes. The bridge captures data and strobes, sets wf and waits for af before issuing a write.
5. **Why avoid waiting for READY before raising VALID?** A permitted receiver may wait for VALID. If both sides wait, progress stops.
6. **How does this design prevent pairing the wrong halves?** A full slot lowers its own READY until the transaction retires. With one slot per half, the pairing is unique.
7. **What happens if only AW arrives?** The address stays buffered. WREADY remains available and independent reads can still proceed.
8. **How many requests can be outstanding?** One read and one write, counting held responses. Only one APB transfer can be active.
9. **What happens on simultaneous AW, W and AR?** All three can handshake when empty. On the next arbitration edge the complete write wins. The buffered read follows.
10. **Can a read see the old value?** Yes, if it proceeds before the write is complete. Wait for the successful B handshake before a dependent read.
11. **Why store RDATA?** PRDATA can change as soon as the APB selection changes. RDATA must remain stable until RREADY accepts it.
12. **What happens when BREADY stays low?** BVALID and BRESP hold. New writes stall, while reads can still proceed.
13. **How are combinational READY loops avoided?** READY depends on reset and registered occupancy and response state. Incoming VALID has no direct path to READY.
14. **What does WSTRB=0010 mean?** Update only bits 15 through 8. The address still identifies an aligned word in this design.
15. **How do AXI protection fields affect access?** The bridge forwards three protection bits. The local targets ignore them, so no access isolation is provided.

## APB and address decoding

16. **What distinguishes setup from access?** Setup asserts selection with PENABLE low. Access keeps selection high and raises PENABLE on the next cycle.
17. **What ends a transfer?** A rising edge with the selected PSEL, PENABLE and PREADY all asserted.
18. **Which request fields stay stable through a wait?** Target selection, address, direction, protection, strobes and write data. PENABLE stays asserted throughout access.
19. **Why gate side effects on completion?** A stalled access spans multiple edges. An ungated counter, FIFO or TX launch could execute repeatedly.
20. **How does WAITS=2 work?** Setup loads two. The first two access edges decrement the count. The third access edge completes.
21. **Why drive read PSTRB to zero?** The strobes indicate valid write byte lanes. Reads have no active write lanes.
22. **How do you select a peripheral?** Check the aperture and alignment, then shift 0001 left by address bits 13 through 12.
23. **Decode 0x40003024.** Page 3 selects the bank. Offset 0x24 is 36 bytes, so the index is 9.
24. **What differs between 0x40003040 and 0x40004000?** The first reaches the bank but misses its implemented range and returns SLVERR. The second misses the entire aperture and returns DECERR.
25. **When is PSLVERR sampled?** On the APB completion edge. The bridge maps it into the appropriate registered AXI response.
26. **Can a peripheral hang the bridge?** Yes. A permanently low PREADY blocks access. Recovery would need a system policy for safely terminating or resetting the affected target.
27. **What is the minimum response latency here?** With idle arbitration, both write halves accepted together or a single read accepted at N, and no waits, the earliest response handshake is N+4.

## Peripherals

28. **Why separate GPIO direction and output?** Software can preload a value before enabling the pad driver, reducing unwanted output transitions.
29. **What if GPIO input is asynchronous?** Synchronize individual slow status bits. Use a coordinated transfer for a coherent multi-bit value. The GPIO block assumes that is done externally.
30. **What does timer CTRL=7 do?** It enables interrupts, selects periodic mode, starts the timer and loads COUNT from RELOAD.
31. **What does RELOAD=0 mean?** The running counter expires on its next tick. Periodic zero therefore produces an expiration every clock.
32. **Why is the interrupt level-sensitive?** Pending remains set until acknowledged. A processor can observe an event even after its original tick.
33. **What does write-one-to-clear mean?** Writing one to a flag clears it. Writing zero leaves it alone. A simultaneous timer expiration takes priority here.
34. **How many clocks transmit one byte at DIV=16?** Ten 8N1 bits take 160 clocks, including start and stop.
35. **How is baud rate calculated?** Divide the peripheral clock by the divisor. Rounding the required divisor creates some baud error.
36. **How is a false start rejected?** After detecting low, the receiver checks again near the middle of the start bit. A high sample returns it to idle.
37. **What is a framing error?** The expected stop bit samples low. This implementation discards the frame and sets a sticky flag.
38. **How does overrun differ from framing?** Overrun means a valid new byte arrived while the previous byte was unread. The old byte is preserved.
39. **Why snapshot DIV?** A software write during a frame should leave that engine's current bit period unchanged. Each engine captures its own divisor at start.
40. **Why is loopback insufficient alone?** Matching TX and RX defects can cancel. The bench also checks the transmitted level for every clock of the expected frame.

## Verification, synthesis and integration

41. **How does the scoreboard differ from the DUT?** It updates a software-style array one byte slice at a time. The RTL merges words with an expanded bit mask.
42. **Why poison inputs after handshakes?** Replacing accepted payloads with unknowns exposes logic that incorrectly uses live inputs later.
43. **How do you check backpressure?** Save the stalled response and compare VALID and payload on the next edge, including the accepting edge.
44. **What does reset testing establish?** Buffered halves, active access and stalled responses can be discarded without a stale response appearing after reset in the exercised scenarios.
45. **What was the purpose of mutation tests?** Each creates a known defect and requires the expected checker to fail. An unrelated timeout would fail the mutation experiment.
46. **Why is 3,000 transactions insufficient to claim coverage closure?** A transaction count does not identify which states, sequences or crosses were observed. Coverage closure requires defined goals and measurement.
47. **What typically infers a latch?** A combinational process leaves a value unassigned on a path, requiring storage. Complete defaults and case branches prevent that here.
48. **Why did Yosys infer registers for the bank?** The entire bank clears asynchronously and reads combinationally. A small flop array with a mux implements those semantics directly.
49. **Can the design meet 100 MHz?** The 10 ns test clock gives no physical timing evidence. A mapped library, constraints, timing analysis and eventually routed parasitics are needed.
50. **What remains for real CPU integration?** Connect the core's load/store protocol, stall and fault handling, address routing and interrupt controller. Run firmware that checks MMIO side effects and traps. The adapter bench exercises synthetic requests only.
