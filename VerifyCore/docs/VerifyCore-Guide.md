# VerifyCore | A DMA controller from first principles

**Learning goal** — Draw the hardware, predict a stalled transfer, explain how a checker can be wrong and defend each reported result. Start with paper. You can follow the worked examples without installing anything.

## 1. The problem

Imagine a processor receives 64 sensor readings in one part of RAM. Another program expects them somewhere else. The processor could execute a loop that loads each reading and stores it at the new location. That ties up execution time and uses the memory port.

A direct memory access controller is a small hardware engine that does the loop. Software supplies a source address, a destination address, a count and a start command. The memory traffic still happens. The benefit is that the processor can do other work while the controller handles the copy, provided the system can share memory.

**Predict** — Does DMA make a single four-byte copy faster? There is no guarantee. Programming the engine can cost more time than a load and store.

## 2. Bytes, words and registers

A bit stores zero or one. Eight bits make a byte. Here a word has 32 bits, so it occupies four bytes. A byte address identifies one byte. The word beginning at byte 16 uses bytes 16, 17, 18 and 19. The next word starts at 20.

RAM holds 4096 bytes or 1024 words. The largest legal aligned word starts at 4092. A word at 4094 would cross the end and also be misaligned. Checking the two lowest address bits for zero tests divisibility by four.

A hardware register keeps a value between clock edges. The software-facing registers are called control and status registers, or CSRs. While idle, put the register index on regno, the value on wdata and raise we for one rising edge.

Index | Program this example | Function
---|---|---
0 | 16 | Source byte address
1 | 64 | Destination byte address
2 | 2 | Number of words
3 | 1 | Enable interrupt
4 | 1 | Launch
5 | Read only | Busy has weight 1, done 2, error 4

A valid launch copies the programmed values into private working registers sp, dp and left. Moving those private pointers leaves the original settings available for a restart. Writes while busy are ignored, including writes on the last commit edge. A held command can launch again when idle. Pulse the write signal.

**Self-check** — What does length 8 mean? Eight words, or 32 bytes. The last word begins 28 bytes after the base.

## 3. Follow the data through the actual design

Assume RAM at address 16 contains 41 and RAM at 20 contains 72. We want 41 at 64 and 72 at 68. There is one memory port. The engine alternates between requesting a read and requesting a write. State 0 is idle, 1 is read and 2 is write.

The controller says it has a request by raising valid. The RAM says it can accept the request by raising ready. Count a transfer only at a rising edge with both high. For reads, RAM supplies data on that edge. For writes, RAM stores the payload on that edge.

Edge | State just before edge | Ready | What happens | Words left after edge
---|---|---|---|---
0 | Idle | — | Start accepted | 2
1 | Read | 0 | Hold address 16 | 2
2 | Read | 1 | Save 41 in payload | 2
3 | Write | 0 | Hold 64 and 41 | 2
4 | Write | 1 | Store 41 at 64 | 1
5 | Read | 1 | Save 72 from 20 | 1
6 | Write | 1 | Store 72 at 68, finish | 0
7 | Idle | — | IRQ clears, done stays high | 0

Cover the final column. Reconstruct it without looking. The count decreases only at edges 4 and 6 because only those edges deliver a word. A reset after edge 4 leaves the first write intact and cancels the rest. The DMA cannot undo a completed write.

The fastest N-word transfer takes 2N service clocks after launch. Each denied beat adds one clock. Two words plus two waits take six service clocks. At a hypothetical 100 MHz that is 60 ns, excluding setup. The project did not measure a maximum clock speed.

## 4. Read SystemVerilog as hardware

Open rtl/dma.sv. Find the condition for start, then the IDLE case, then RD and WR. Read each assignment as a decision about the next stored value.

- Continuous assignments describe signals derived from current inputs and registers.
- The combinational case selects what software sees on rdata.
- The clocked always_ff block describes registers. A nonblocking assignment schedules a new value. Other expressions at that edge still see the old one.
- In the write branch, left <= left - 1 and if (left == 1) belong together. When the old count is one, this write finishes the job.
- When ready is low, no working register needs to change. Holding the register values keeps the request stable.

**Try a change mentally** — If the code checked left == 0 instead, the final legal write would leave zero and schedule another read. The next write could go outside the destination. A completion check should catch the mistake before that write occurs.

## 5. Reject dangerous commands before touching RAM

Treat a range as [base, base + 4 × words). The end is excluded. A two-word source at 16 spans [16,24). A destination at 24 is safe. A destination at 20 intersects the source. Writing the first output there would destroy the second input before it was read. This design rejects both directions of overlap and identical bases, even when one direction could be copied safely.

Reject zero, more than 64 words, unaligned bases, out-of-range bytes and reserved configuration bits. Widen endpoint arithmetic to preserve carry. For example 0xfffffffc plus four is 0x100000000. A 32-bit sum would look like zero. The RTL uses the low seven length bits for arithmetic and independently rejects every count outside 1 through 64.

An invalid launch sets error with no memory traffic or interrupt. Error remains until reset or another launch. A successful copy sets sticky done. IRQ lasts one cycle only when enabled. Poll status if the software might miss a pulse.

## 6. Build a test that knows the answer

A waveform shows what happened. A self-checking test also decides whether it was correct.

1. A generator creates a Copy object. The default suite contains 29 directed scenarios and 150 random ones from seeds 17, 73 and 2027.
2. The Python oracle takes a snapshot of the source and calculates each expected address from the original base plus four times the index. It stores an expected RAM image. It never reads the design's result to form its answer.
3. Each line of the vector file specifies inputs and the expected pre-edge observations. The SV driver applies inputs before sampling. The RAM model updates separately at the clock edge.
4. The monitor samples the signals. The scoreboard checks state, count, command, status, address, data, stalls and IRQ. A mismatch ends simulation with a detector name.
5. At the end, the checker compares every RAM word. An accidental extra write can leave the requested destination correct while damaging another location.

Why compare twice? A final memory image can hide two identical writes to the same location. A beat checker can miss a flaw in how a RAM model commits a write. The two checks answer different questions.

## 7. Understand UVM by following one object

Universal Verification Methodology is a SystemVerilog class library. A sequence creates an item with randomized legal addresses, count and interrupt mode. The sequencer passes it to a driver. The driver programs CSRs through a virtual interface, which is a handle to real signals. The configuration database distributes that handle.

The monitor observes the bus independently. It publishes each observation through an analysis port. The scoreboard remembers an accepted read and compares the following write. The coverage subscriber counts length category and interrupt combinations. The agent groups the driver, sequencer and monitor. The environment connects the agent and subscribers. The test holds a phase objection until all commands finish. Factory registration lets a different class be substituted during construction.

Here one Accellera UVM test runs 12 legal copies with periodic stalls. Six commands force length and IRQ combinations. Six retain randomized length and mode. The broader Icarus suite covers illegal commands and mid-transfer reset. State exactly which environment tested each behavior.

## 8. Debug a real failure

The first UVM run reported 11 errors. It appeared to finish a 64-word command only six clock periods after the previous completion. That violates the lower bound of 128 service periods. The most useful question was whether the monitor had actually seen 64 writes.

Done was sticky. On the next start edge, the monitor set active and immediately saw the old done value. The RTL cleared done later in that simulation time step. The observer had prematurely closed the new operation. Excluding the launch sample from completion detection fixed it. A separate reporting issue counted the COPY summary line as another transaction. The runner now counts only UVM_INFO transaction lines.

**Practice** — Explain why adding an arbitrary delay would be a poor fix. A delay depends on simulator timing. The protocol specifies which event counts as a completion, so the monitor should recognize that event explicitly.

## 9. Interpret the evidence honestly

- The final baseline passed 179 cases over 37,874 sampled cycles. The separate UVM smoke passed with zero errors and fatals. Two warnings describe disabled DPI functionality and omitted component-name checking.
- The Python tracker counted 42 defined functional bins. Examples include reset while writing and a long read stall. Hitting every bin does not cover every address or every RTL branch.
- A concurrent assertion expresses a temporal rule. For example, a stalled request this cycle must still be stable next cycle unless reset intervenes. Icarus uses immediate checks. Verilator runs bound concurrent properties during UVM.
- Seven controlled defects were caught. For an incorrect stride, the second destination address is the first visible mistake. For a dropped IRQ, RAM can be perfect and the test still fails.
- Formal verification explores possible inputs symbolically. The 12-step Yosys query found no violation of its selected rules under initial reset. A separate witness reaches a write and IRQ. A 64-word transfer cannot finish within this bound.
- Synthesis translated RTL to 1,703 generic logic cells. The flow lacks a physical target, floorplan and timing constraints. Never quote an area, power or maximum frequency from that count.

## 10. Seven-day mastery plan

Day | Work for 60–90 minutes | Prove it to yourself
---|---|---
1 | Draw the registers and RAM. Compute three legal and three illegal ranges. | Explain why 3840 is the last base for 64 words.
2 | Rebuild the timing table with three write stalls. | Predict every pointer change and the IRQ edge.
3 | Read rtl/dma.sv and run make sim. Open results/dma.vcd. | Locate the first accepted write and the next idle sample.
4 | Trace tests/cases.py through verification/model.py and verification/tb.sv. | Add a legal adjacent copy in the reverse direction and predict the result.
5 | Run make regression. Pick one mutant. | Explain its first failing assertion before opening the log.
6 | Run make uvm after installation. Draw the analysis path. | Explain sticky done and the initial false failure without notes.
7 | Run make formal and make synth. Practise the 50 interview questions. | Give a two-minute demo including a limitation and one new test you wrote.

## 11. A defensible interview answer

“I worked on a single-channel DMA that copies up to 64 words through one ready/valid port. I checked accepted beats and final memory independently. I can show a case where the hardware behaved correctly but an observer sampled sticky completion on the next launch. I also tested whether the environment rejected seven controlled defects. The formal result covers 12 steps, and the port is a custom protocol.”

Use this wording only after you can reproduce and explain the work. Be transparent about generated scaffolding. A small extension you personally design, test and debug is strong evidence of ownership.
