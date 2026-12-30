# CPU walkthrough

## One instruction, one state update

Imagine a tiny calculator with numbered storage boxes. The PC holds the byte address of the next instruction. The ROM returns a 32-bit pattern. Decode identifies the action, the register file supplies two values, and the immediate generator extracts any constant. Combinational logic settles during the cycle. On the rising edge the PC, selected register or RAM word can change. Reset is synchronous, active high. Hold it through at least one rising edge.

Example at PC 0x0c in [Fibonacci](../programs/fibonacci.lst): 0x00208233 selects ADD x4,x1,x2. In iteration one, x1=0 and x2=1. The ALU produces 1. The edge writes x4=1 and PC=0x10. Later instructions move x2 to x1, move x4 to x2, decrement x3 and test it. The branch at 0x1c adds −16 to its own PC to return to 0x0c. After ten iterations the store at 0x20 writes 0x37 to RAM byte address zero.

## Implemented encodings

| Form | Instructions | Operation |
|---|---|---|
| R | ADD, SUB, AND, OR, XOR | Binary 32-bit arithmetic or logic |
| R | SLL, SRL, SLT | Shift by rs2[4:0] with zero fill, or signed comparison yielding 0 or 1 |
| I | ADDI | Add a signed 12-bit constant |
| I, S | LW, SW | Aligned 32-bit transfer at rs1 + signed offset |
| B | BEQ, BNE | Compare for equality or inequality, then use PC + signed offset if taken |
| U | LUI | Copy instruction bits 31 through 12, zero the low 12 bits |
| J | JAL | Write PC + 4 to rd and redirect to PC + signed offset |
| I | JALR | Write PC + 4 to rd and redirect to (old rs1 + signed offset) with bit zero cleared |

Arithmetic wraps modulo 2³². x0 is wired to zero. Writing x0 discards the register result while preserving control flow and address checks. Instructions use opcode [6:0], rd [11:7], funct3 [14:12], rs1 [19:15], rs2 [24:20], funct7 [31:25] where those fields apply. B and J offsets have an implicit low zero. The instruction index is PC divided by four. Listings use decimal register numbers, hexadecimal byte PCs and machine words. SW takes source, base, offset. Branches take rs1, rs2, byte delta. LUI takes rd and an unshifted upper field. Raw rows contain machine words.

## Integration contract

The nanocore wrapper selects the single-cycle core by default. Compile with -DPIPELINE to select the pipeline. IMAGE is a 256-line hex file, defaulting to Fibonacci. The testbench replaces the ROM contents during reset. The memory wrapper is intended for simulation or targets supporting initialized ROM. Use the core interfaces directly for ASIC memory integration.

| Port | Meaning at a rising edge |
|---|---|
| pc, insn | Fetch address out and combinational instruction in |
| addr, wdata, we | Data address, store payload and qualified write enable. Ignore payload unless used |
| rdata | Current combinational load data. External memory must tolerate unrelated address values |
| valid, retire_pc, retire_insn, next_pc | Successful retirement and architectural successor, meaningful when valid |
| reg_we, wb | Register write to retire_insn[11:7] and its value |
| stalled, flushed | Front-end hold and taken redirect events |
| fault | Stop indication. Read retire_pc for the offending address |

Instruction and data windows are separate, each 0 through 1023 bytes. Both read asynchronously. RAM writes on a rising edge and is uninitialized at power up. Reset clears registers and PC and invalidates pipeline entries. It preserves RAM. Both memories use bits [9:2] internally. The CPU checks range and alignment before side effects. Reading unwritten RAM is outside the tested contract. Only whole words are observable.

Illegal encodings, misaligned taken targets, invalid fetch PCs and invalid data accesses suppress that instruction's effects. A jump to an aligned out-of-window PC completes before the subsequent fetch faults. The single-cycle core holds its PC with fault high while the bad input persists. The pipeline stops fetch, drains older work and pulses fault at WB for one cycle. Reset restarts it. On a pipeline fault the fetch PC may be ahead of the faulting PC.

## Five stages

![Pipeline](stages.svg)

1. IF reads the instruction at PC and speculates PC + 4.
2. ID decodes, reads operands and bypasses a simultaneous WB write. A stalled instruction remains here.
3. EX selects forwarded operands, computes a result and resolves branches. A matching MEM producer wins over WB. Forwarding covers store data, branch comparisons and JALR bases.
4. MEM reads RAM or commits a store. A load result becomes available via WB. An immediately dependent instruction needs one bubble. The detector checks which operands are actually used and ignores rd=0.
5. WB writes the register file and exposes the retired instruction. Stores have already written RAM in MEM, so store and retirement signals can refer to different instructions.

A taken redirect invalidates both younger instructions, costing two slots if execution continues. On a load-use stall the PC and IF/ID register hold, EX receives a bubble and older instructions proceed. An invalid payload may contain stale values. Only qualified signals change state.

## Limits

Unsupported base instructions include AUIPC, SLTI, SLTIU, SLTU, XORI, ORI, ANDI, SLLI, SRLI, SRAI, SRA, BLT, BGE, BLTU, BGEU, LB, LBU, LH, LHU, SB, SH, FENCE, ECALL and EBREAK. There are no compressed, multiply/divide, atomic, floating-point, CSR or privileged extensions. No interrupts, exception handler, operating system support, cache, bus handshake, wait states or branch predictor. A synchronous SRAM would require a timing and control redesign. The terminal JAL x0,0 is a loop recognized by the test harness. There is no hardware halt instruction.
