# Fourteen days to rebuild SiliconFlow

Allow 60–90 minutes per day and additional machine time for routing. Keep an engineering notebook with four columns for prediction, command, observation and explanation. Begin by hiding the supplied answer. End by explaining one mismatch from memory. Use a clean extracted copy for experiments.

## Day 1 · Follow one bit
A flip-flop is a camera that samples D on an edge. A wire can change between snapshots. Draw the five blocks in ARCHITECTURE.md, then open rtl/alu.sv and circle every nonblocking assignment. Predict where a=2 and b=3 are stored immediately after a rising edge. Trace the sum 5 one edge later. Why do two register banks give one interval?

## Day 2 · Numbers have two meanings
On four bits 1111 means 15 or −1. Add 1 to obtain 0000 with carry. Add 1 to 0111 for signed overflow with no carry. Scale the examples to 32 bits and compute C, Z and V for 80000000 minus 1. Check against reference_model/generate.py. Why is subtract carry called no borrow here?

## Day 3 · Build an oracle
The reference uses unbounded integers, then reduces modulo 2³². Its queue works like a delayed answer sheet. Run python3 reference_model/generate.py. In results/base.mem split a line into 2, 8, 8 and 9 hexadecimal digits. The first field packs reset, valid and opcode. The last packs valid, Z, C, V and result. Decode the first three rows. What should a reset do to queued results?

## Day 4 · Catch a real bug on purpose
Run make test. Open results/base.vcd with GTKWave and display clk, op, a, b, expected and result in hexadecimal. Change >>> to >> in a disposable RTL copy. Predict the sign-fill error for 80000000 shifted by one. Rerun and identify the first mismatch in reports/test.log. Restore the file and rerun. Why is the stimulus at the failing edge usually the wrong transaction to inspect?

## Day 5 · Trade registers for logic depth
Multiply 3 by 65538 as 3×2 + (3×1 shifted left 16). Draw the two partial-product registers. Follow a multiply immediately followed by XOR through SPLIT. Run the two simulations and compare valid counts. Reset discards a longer queue in SPLIT. How can throughput remain identical?

## Day 6 · Translate logic into cells
Run make synth and zoom into reports/base.svg. Identify the adder and output mux. Search base.synth.log for “No latch”, “Number of cells” and “Chip area”. Subtract 105 sequential cells from 3694 mapped cells. Why can two designs with equal gate counts differ in area?

## Day 7 · Verify a transformation
Run make gates and make formal separately. A test checks chosen examples. An equivalence proof reasons about the compared models under its assumptions. Find the matching endpoints and unproven count. Compare the two netlist filenames used by the commands. Would passing the generic comparison prove layout connectivity?

## Day 8 · Budget time
Copy constraints/alu.sdc and sketch the path below. With a 20 ns clock, 0.25 ns uncertainty and 0.10 ns setup, ideal required time is 19.65 ns. Arrival at 12 ns leaves 7.65 ns. Recalculate at 10 ns. Find the real values under STAGE synth in flow.log. Why does a period change generally leave same-edge hold unchanged?

```mermaid
flowchart LR
 A["Launch Q"] --> B["Gates"] --> C["Wire RC"] --> D["Capture D"]
 K["Clock"] --> A
 K --> D
```

## Day 9 · Plan the floor
Run make physical. The floorplan is a room with seats on fixed rows. At 45% utilization a 36000 µm² circuit initially asks for 80000 µm² of core. Compare with CoreArea in the log. Read DIEAREA and UNITS in floorplan.def. Convert 307405 database units at 1000 units per micron. Why is die area larger than core area?

## Day 10 · Place and power
Find add_pdn_stripe in openroad/pdn.tcl. Follow metal 1 rails through metal 4 to metal 5. Compare the first and final coordinates of a cell in floorplan.def and placed.def. For a net spanning x=2 to 12 and y=5 to 13 the HPWL is 18 µm. Calculate another example. Can a low average utilization hide a local routing bottleneck?

## Day 11 · Distribute the clock
Imagine a school bell reaching rooms through different corridors. In the baseline log find the sink count and the first hold repair message. Compare the placed and CTS minimum slack. A clock arriving 0.1 ns later at capture can consume 0.1 ns of hold margin. Why can adding a data buffer help?

## Day 12 · Route and extract
Inspect final.def for ROUTED and a via. Trace one net name to final.spef using its name map. Find *CAP and *RES and read the file units before calculating. For 100 Ω driving 10 fF the RC product is 1 ps. Compare cts and routed path reports. How can a physically longer path still be faster after resizing?

## Day 13 · Inspect the manufactured shapes
Open alu.gds with KLayout, press the hierarchy expansion control and toggle layers 68 through 72. Run make drc and make lvs. Inspect the actual enabled checks in the deck and read the match decision. Imagine two legal metal rectangles with a missing via. Which check is more likely to detect the open?

## Day 14 · Defend a decision
Run make ppa and inspect the table and raw reports. Compare periods while holding routing fixed, then compare utilization with period fixed. Calculate percent area change as 100 × (new − old)/old. Pick a design for a one-cycle client. Present it in 30 seconds, name a limitation, and reproduce one number with grep. Can you distinguish a signoff claim from a single-corner experiment?
