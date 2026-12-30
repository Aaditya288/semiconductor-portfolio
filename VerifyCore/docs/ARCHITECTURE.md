# Hardware and verification architecture

## Data path

```mermaid
flowchart TD
 CPU[CSR master] --> R[Source, destination, length, config]
 R --> V[Range and overlap checks]
 V --> F[Transfer FSM]
 R --> P[Working pointers and count]
 F --> P
 P --> A[Address mux]
 A --> M[Shared memory port]
 M -->|Read data| B[32-bit holding register]
 B -->|Write payload| M
 M -->|Ready| F
 F --> S[Status and IRQ]
 S --> CPU
```

## State machine

```mermaid
stateDiagram-v2
 [*] --> IDLE
 IDLE --> READ: valid command
 IDLE --> IDLE: no launch or rejected command
 READ --> READ: stalled
 READ --> WRITE: accepted read
 WRITE --> WRITE: stalled
 WRITE --> READ: accepted with more words
 WRITE --> IDLE: accepted last word
```

Reset overrides every arrow. The request and IRQ are gated by reset. Busy reflects registered state until the reset edge. The internal pointers advance even after the last word, so a final pointer may equal 4096 while idle. Memory must ignore the address whenever valid is low.

## Programming interface

Index | Register | Access | Meaning
---|---|---|---
0 | SRC | RW | Byte address
1 | DST | RW | Byte address
2 | LEN | RW | 1 to 64 full words
3 | CFG | RW | IRQ enable at bit 0, upper bits must be zero
4 | CTRL | WO | Bit 0 launches, reads zero
5 | STATUS | RO | Error at bit 2, done at bit 1, busy at bit 0
6,7 | Reserved | — | Zero, writes ignored

One synchronous write using we, regno and wdata. Reads are combinational on the same regno. No ready or write queue on the CSR side. A held start write can retrigger once idle. Pulse we for one clock. Start signals a sampled command attempt including rejected ones. Invalid commands set error and clear done without IRQ. An accepted command clears sticky status. Writes to ordinary configuration registers leave sticky flags alone. See [contract and tests](PLAN.md).

## Port timing

Example for one word from byte 16 to 64, CFG=1. Each column describes the sample immediately before a rising edge. A is the value at byte 16. X means irrelevant.

Sample | State | Start | Valid | Ready | Wr | Addr | Read data | Payload | Done | IRQ
---|---|---|---|---|---|---|---|---|---|---
0 | IDLE | 1 | 0 | 1 | 0 | X | X | X | 0 | 0
1 | READ | 0 | 1 | 0 | 0 | 16 | X | X | 0 | 0
2 | READ | 0 | 1 | 1 | 0 | 16 | A | X | 0 | 0
3 | WRITE | 0 | 1 | 0 | 1 | 64 | X | A | 0 | 0
4 | WRITE | 0 | 1 | 1 | 1 | 64 | X | A | 0 | 0
5 | IDLE | 0 | 0 | 1 | 0 | X | X | X | 1 | 1
6 | IDLE | 0 | 0 | 1 | 0 | X | X | X | 1 | 0

```mermaid
sequenceDiagram
 participant C as CPU
 participant D as DMA
 participant M as RAM
 C->>D: Start
 D->>M: Read address 16
 M-->>D: Ready low
 D->>M: Hold address 16
 M-->>D: Ready high, data A
 D->>M: Write A at 64
 M-->>D: Ready low
 D->>M: Hold address and A
 M-->>D: Ready high
 D-->>C: Done and one-cycle IRQ
```

One shared port, no separate read response. RAM must present stable read data at the accepted edge. No byte enables. For N words, service takes 2N plus all wait cycles after launch. Peak payload rate is two bytes per clock. Memory traffic is twice the payload. No clock frequency is assumed.

## Verification paths

```mermaid
flowchart TD
 T[Directed cases and seeded generator] --> O[Python snapshot oracle]
 O --> V[Cycle transactions]
 V --> D[SV driver]
 D --> DUT[DMA]
 DUT <--> M[SV RAM]
 DUT --> L[Monitor]
 L --> S[SV scoreboard]
 V --> S
 O --> G[Final RAM comparison]
 M --> G
 L --> C[Python bin counts]
 O --> C
```

The Python model derives each planned beat from the original word index. The SV driver sets up before the rising edge. The checker samples after settling, ahead of the edge. It checks internal state and remaining count as well as externally visible behavior. RAM writes occur on the edge. One full-memory comparison ends the suite. The trace includes all cases.

```mermaid
flowchart TD
 Q[Sequence] --> SQ[Sequencer]
 SQ --> D[Driver]
 D --> I[Virtual interface]
 I <--> H[DMA and RAM]
 I --> M[Monitor]
 M -->|Analysis port| S[Scoreboard]
 M -->|Analysis port| C[Coverage subscriber]
 H --> P[Bound assertions]
```

The UVM agent contains driver, sequencer and monitor. The environment connects analysis subscribers. The test holds an objection through the sequence. UVM runs only valid, non-overlapping copies with periodic stalls. It compares accepted reads to writes and counts completions. The broader error, reset and memory-integrity checks run in the vector suite. Extending this UVM monitor to mid-command reset or busy CSR traffic would require flushing scoreboard state and mirroring only accepted configuration writes.
