# NanoCore RV32 | 30 interview questions

Try to answer each aloud before reading its explanation.

## State and instructions

1. **What makes this a processor instead of a calculator?** A PC selects a stored instruction. Its bits select operands, an operation and the next PC, so a sequence of operations runs automatically.
2. **Why does the PC increment by four?** Each instruction occupies four bytes. The PC is a byte address, so the next sequential address after 0x0c is 0x10.
3. **Why does the ROM use address bits 9 through 2?** Discarding two alignment bits converts a byte address to a word index. Eight bits select one of 256 words.
4. **How many physical register bits are writable?** 31 × 32 = 992. x0 is a constant. The PC adds another 32 bits of state.
5. **What does single cycle mean?** In normal execution one instruction updates architectural state on each rising edge. All combinational work must settle within one period.
6. **Why separate instruction and data memory?** A load needs instruction fetch and a data read during the same cycle. Two memory interfaces allow both operations.
7. **What do the decoder and control unit do differently?** Decode identifies the instruction from its fields. Control converts that operation into enables and operand-use flags.
8. **Walk through ADD x4,x1,x2.** Decode reads x1 and x2, the ALU adds them, and the write port updates x4 at the edge. PC advances by four.
9. **What happens when 0x7fffffff is incremented?** The result wraps to 0x80000000. Signed interpretation changes from the largest positive value to the most negative one.
10. **Why cast both inputs in SLT?** Unsigned comparison would treat 0xffffffff as larger than 1. Signed comparison interprets it as −1, so the result is 1.

## Addressing and control flow

11. **Why mask shift distances?** RV32 register shifts use five low bits. Shifting by register value 33 therefore shifts by one.
12. **How does ADDI encode −1?** Its immediate field is 0xfff. Sign extension copies the top bit to produce 0xffffffff.
13. **What is LUI for?** It places a 20-bit field in the high bits. LUI x1,0x80000 produces 0x80000000.
14. **How does SW differ from LW?** SW writes rs2 to memory at base plus offset. LW reads the word there into rd. SW splits the immediate around register fields.
15. **Why does the Fibonacci branch use −16?** The branch is at 0x1c and the loop begins at 0x0c. Subtracting those addresses gives −16 bytes.
16. **What does JAL save?** It writes the address of the following instruction, PC + 4, and redirects relative to the current PC. Using x0 discards the link.
17. **Why clear bit zero for JALR?** The instruction defines that bit as zero in its target. This design additionally requires bit one to be zero because instructions are four bytes wide.
18. **What happens for an unaligned store?** The execution logic signals a fault and suppresses the write. The testbench checks that no unexpected store appears.
19. **Why is the terminal jump useful?** It creates a stable program endpoint without inventing an instruction. The bench stops after the first retirement of that jump.
20. **Can a normal RV32I binary run here?** Only if every executed instruction and memory access fits this subset and memory map. Ordinary compiler output may use unsupported instructions.

## Pipeline and evidence

21. **What is a RAW hazard?** A younger instruction needs a value before an older instruction writes it. Forwarding can supply the pending value directly.
22. **Why does MEM win over WB when both match?** The MEM instruction is younger, so its value is the latest preceding write to that register.
23. **Why is there a load-use stall?** The load in EX has only an address. One bubble lets the data reach WB, where EX can forward it to the dependent instruction.
24. **How do you avoid a false stall?** Check whether the consumer really uses the matching source field and ignore producers targeting x0. Immediate bits can look like a register number.
25. **How does a taken branch prevent a wrong store?** EX redirects fetch and invalidates younger IF and ID work before it can reach MEM. Older valid operations still complete.
26. **Explain the 61 clocks for sum.** There are 41 retired instructions, four fill/drain cycles, six load-use bubbles and ten slots lost to five continuing taken branches.
27. **How would you prove the pipeline faster?** Compare cycles times measured clock period on the same workload and memory system. For sum its period must be below 41/61 of the single-cycle period to win.
28. **How does differential checking find bugs early?** It compares each retired PC, instruction, successor and register write against the model. The SLT mutation failed at PC 0x14 even though later writes might hide the error.
29. **Why are generic counts and mapped area different?** Generic primitives describe logic. ABC chooses real library cells, each with a characterized area. Routing and empty floorplan space are excluded.
30. **What remains before claiming a physical implementation?** Integrate realistic memories, constrain the system, floorplan, place, build the clock tree, route, extract parasitics, check setup and hold across corners and complete physical verification.

### Practice exercise

Change the Fibonacci loop count to 11 and the expected answer to 89 in sim/programs.py. Predict the additional instructions and redirects before running make test. Each extra iteration adds five instructions and one continuing taken branch. Expect five more single-cycle clocks and seven more pipeline clocks.
