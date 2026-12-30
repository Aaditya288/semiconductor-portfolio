# A transaction at a rising edge

Drive inputs before the edge. At edge n with rst=0 and in_valid=1 the ALU accepts a request. At edge n+1 the baseline output registers update. Sample just after that edge. SPLIT responds at n+2. Both accept one request per cycle, with no stall or ready signal. At any edge with rst=1 the synchronous active-high reset cancels pending work and clears observable outputs. The datapath registers can keep toggling. Initialize with a reset edge. Bubbles produce zero data and deassert all flags.

|Decimal op|Function|Example|
|---|---|---|
|0|ADD modulo 2³²|FFFFFFFF + 1 gives 0, C=1 Z=1|
|1|SUB modulo 2³²|0 − 1 gives FFFFFFFF, C=0|
|2|signed A < B|FFFFFFFF < 1 gives 1|
|3|unsigned A < B|FFFFFFFF < 1 gives 0|
|4,5,6|AND, OR, XOR|6 XOR 3 gives 5|
|7,8,9|left logical, right logical, right arithmetic|80000000 shifted right arithmetically by 1 gives C0000000|
|10|signed product, low 32 bits|−3 × 7 gives FFFFFFEB|
|11–15|reserved, return valid zero|Z=1|

Shift counts use B[4:0], so 32 becomes 0. C means unsigned carry on ADD or no borrow on SUB. V flags a signed result outside [−2³¹,2³¹−1] on ADD/SUB. Other operations clear C and V, including truncated MUL. Z tests the returned word on valid cycles.

```mermaid
flowchart TD
 I["A, B, opcode and valid"] --> R["Input registers"]
 R --> M["Multiplier"]
 R --> L["Arithmetic, logic and shifts"]
 M --> S["Opcode selection"]
 L --> S
 S --> Z["Zero detection and flags"]
 Z --> Q["Registered response"]
```

For SPLIT, write B = H × 65536 + L. Stage one registers A×L modulo 2³² and the low 16 bits of A×H, as well as the nonmultiply result, flags and control. Stage two adds the shifted partial product or selects the delayed nonmultiply value. Signed and unsigned operands differ by multiples of 2³², which vanish in the low word. This identity fails for a full-width high word. The extra stage can shorten the last adder path but also adds clock load. See reports/base.svg and split.svg for Yosys elaborations.
