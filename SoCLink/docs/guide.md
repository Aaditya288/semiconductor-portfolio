# Learn SoCLink in seven days

## First principles

A CPU stores a number at an address. A decoder decides whether that number goes into memory or changes hardware. Try writing 1 to 0x40000008, then 1 to 0x40000004. The first write enables the driver for pin 0. The second raises its output latch. The GPIO input register shows the external input, so simulation requires an explicit connection to observe the output there.

AXI splits a write into an address envelope and a data envelope. The bridge saves whichever arrives first. At each rising edge ask two questions. Is the sender offering something? Is the receiver ready? Only two yeses move the item. The bridge later sends a receipt on B. Reads use AR for the request and R for both data and status.

APB uses a different rhythm. First select a device and describe the transfer. Then enable the access. If the target needs time, keep the description steady. Only the final ready edge updates a register. This matters for UART, where launching a byte twice would be visible outside the chip.

## Worked example

The first bank write stores 0x12345678. A second write presents 0xDEADBEEF with strobe 0101. From the right, byte 0 becomes EF, byte 1 stays 56, byte 2 becomes AD and byte 3 stays 12. Expected readback is 0x12AD56EF. Compare the byte loop in the testbench with the mask expression in the bank.

## Seven sessions

Allow 60–90 minutes per session. Start each day by drawing yesterday's logic from memory. Keep experiments in a separate copy.

| Day | Work | Evidence you understand it |
|---|---|---|
| 1 | Run make sim, open the first 400 ns and mark AW, W, B, AR and R transfers. | Explain why AWVALID alone cannot update a register. |
| 2 | Read bridge.sv. Trace af, wf and rf. Draw W arriving seven clocks early. | Predict which READY stays high and explain what happens to a read. |
| 3 | Sketch the three states. Run with WAITS=5 using the commands below. | Count setup and access clocks and locate the single commit edge. |
| 4 | Decode all four pages. Write a new masked bank test and check GPIO pins. | Predict the value after mask 1010 and explain wrong-page errors. |
| 5 | Trace CTRL=5 with reload 8. Sketch the 8N1 bits of 0xA5. | Explain why a held IRQ needs acknowledgment and why RX reads consume data. |
| 6 | Read the passive monitor. Run make mutations. Add one new deliberate failure in a temporary copy. | Identify the first bad edge and the checker that detects it. |
| 7 | Run make synth. Inspect both SVGs. Explain the warning and adapter handshake. | Record a three-minute demo and answer ten random interview questions without notes. |

```bash
mkdir -p build
iverilog -g2012 -s system_tb -Psystem_tb.WAITS=5 -o build/five rtl/*.sv tb/system_tb.sv
vvp build/five +seed=37
```

For a trace of that experiment, run with +trace in a separate copy because it overwrites the system VCD. Rerun make sim to restore the release configuration.

## Interview demo and résumé

Show one delayed write in the VCD. Explain the byte result above. Then show the negative control that ignores PREADY, and finally the Yosys warning. Be specific about what you personally implemented, changed and reproduced. If you only downloaded this repository, presenting it as independent work would be misleading.

After reproducing and understanding the project, adapt these bullets to your actual contribution.

- Validated a 32-bit AXI4-Lite to APB4 subsystem with GPIO, timer, 8N1 UART and a 16-word bank using 3,000 randomized register transactions and directed protocol tests.
- Exercised independent AW/W arrival, response backpressure and 0/2/7 APB wait cycles. Confirmed that six injected RTL defects triggered expected diagnostics.
- Analyzed Yosys synthesis results for 3,530 generic hardware cells, including 922 flip-flops and zero inferred latches.

A worthwhile personal extension is to add a timer prescaler. Define what happens on writes while running, test divider values 1 and 4, then report the change in storage and combinational cell counts.
