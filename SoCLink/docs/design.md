# Interface contract

## Ordering and timing

All bus signals use the rising edge of clk. Assert resetn low asynchronously and release synchronously at system level. Reset drops partial requests, pending responses and APB activity, clears stores and sets TX idle high. Reset the host at the same time. Requests transfer on VALID and READY together. A sender holds payload and VALID until accepted.

Each direction supports one outstanding transaction including a stalled response. AW and W each have a private slot. Either can arrive first, with no finite skew limit. AR is independent. READY depends on stored state and reset. The arbiter observes previously captured slots in IDLE. A complete write wins a tie. A read can pass a partial write. A response stall blocks new requests only in its own direction. The other direction can still use APB. Wait for B before issuing a dependent read. There are no IDs, bursts, reordering queues or timeouts.

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> IDLE: incomplete or no request
    IDLE --> IDLE: rejected address produces DECERR
    IDLE --> SETUP: complete mapped request
    SETUP --> ACCESS: next clock
    ACCESS --> ACCESS: PREADY low
    ACCESS --> IDLE: PREADY high captures response
```

SETUP selects exactly one target with PENABLE low for one cycle. ACCESS keeps selection and payload unchanged with PENABLE high. Only a rising edge with selection, enable and ready completes a transfer. PREADY outside ACCESS is ignored. The bridge drives PSTRB low on reads, forwards AxPROT as PPROT and carries the full address. Local peripherals ignore protection attributes. Add a firewall upstream if privilege matters.

For a complete request accepted at edge N on an idle bridge, setup begins after N+1 and access after N+2. An unstalled target completes at N+3. The earliest response handshake is N+4. The bank adds WAITS clocks, default 2. A target that never becomes ready blocks APB indefinitely.

## Address map

Use aligned 32-bit byte addresses. The aperture is 0x40000000 through 0x40003FFF. Bits 13 and 12 choose one 4 KiB page. Offsets below are hexadecimal. Byte lane 0 is bits 7 through 0. Each asserted WSTRB updates one byte at the aligned address. A zero mask on a writable register has no effect. Unsupported directions still error. Reserved data bits read zero and ignore writes.

| Base | Offset | Register | Access | Reset and meaning |
|---|---|---|---|---|
| 0x40000000 | 00 | GPIO_IN | RO | Live gpio_in |
| | 04 | GPIO_OUT | RW | 0, output latch |
| | 08 | GPIO_DIR | RW | 0, one enables corresponding pad driver |
| 0x40001000 | 00 | RELOAD | RW | 0, period in clocks |
| | 04 | CTRL | RW | 0, bits 2 IRQ enable, 1 periodic, 0 run |
| | 08 | COUNT | RO | 0, remaining clocks |
| | 0C | PENDING | RW1C | 0, write bit 0 high to acknowledge |
| 0x40002000 | 00 | TX | WO | Write byte 0 to launch |
| | 04 | RX | RO | Read byte 0 and consume it |
| | 08 | STATUS | mixed | 0, bits 3 overrun, 2 framing, 1 RX valid, 0 TX busy |
| | 0C | DIV | RW | 16, low 16 bits, valid range 4 to 65535 |
| 0x40003000 | 00–3C | WORD[0..15] | RW | 0, stride 4 bytes |

**Responses.** OKAY = 00. Unaligned or outside the aperture returns DECERR = 11 before APB. Unimplemented offsets, forbidden access, empty RX, busy TX with lane 0 active and invalid divisor writes return SLVERR = 10 via PSLVERR. Failed reads return zero. Failed writes have no register side effects. Timers and serial engines keep running.

**GPIO.** Connect gpio_dir to pad output enables. gpio_out always shows the latch. Use synchronous gpio_in or external synchronization and debounce. There is no internal tristate driver.

**Timer.** Writing CTRL lane 0 reloads COUNT, even when stopping. A running timer expires after max(1, RELOAD) clocks. One-shot clears run and count. Periodic reloads automatically. A simultaneous RELOAD update takes effect on a later reload. CTRL has priority over counting. Expiry beats pending clear. IRQ is pending AND enabled. Disabling IRQ masks the output and leaves the flag intact.

**UART.** Idle high, one low start, eight LSB-first data bits, one high stop. DIV is clocks per bit. Use round(clock frequency / baud). At 50 MHz, DIV 434 gives about 115207 baud. This is arithmetic only. RX uses two synchronizer flops and a single midpoint sample. It rejects false starts and drops bad-stop frames. Each engine snapshots DIV on its own start. Reconfigure while both ends are idle. A second byte arriving while full sets overrun and preserves the older byte. A concurrent pop makes room for the new byte. Write ones to STATUS bits 2 and 3 to clear errors. New errors win. RX consumption occurs at APB completion even if AXI R is stalled. No parity, deep FIFO, oversampling or flow control.

## Optional RISC-V host

Connect the matching AXI ports of rv_adapter and soclink as in ../tb/adapter_tb.sv. A core's load/store unit must present req, store, address, value and bytes until req AND accept. Retire the request once. Stall the core until done, a single-cycle completion with result and fault. The adapter drives protection 000. Use an aligned address and place byte data in the selected lanes. Subword loads need extraction and extension in the host. A core holding req through done must gate it to prevent duplicate requests. Route faults to the host's exception logic and irq to the platform's interrupt controller.

See ../sw/demo.c for GPIO, bank, timer and UART operations. It assumes ordered, uncached device memory and exclusive UART ownership. Configure the platform's memory attributes, fences and interrupt routing before use. No boot code or CPU execution is included.
