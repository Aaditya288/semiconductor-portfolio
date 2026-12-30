# Debug diary and reproduction notes

## Keep logical and physical failures separate

The two RTL regressions use an identical transaction stream with different expected latency. Both mapped netlists were simulated independently. The vector comparison has 36 bits. A false pass is possible if both the oracle and RTL misunderstand the specification, so use the signed examples in ARCHITECTURE.md when reviewing it. Neither the random distribution nor functional simulation proves timing.

## Recover from integration failures

Classic drove the linter, but Debian Yosys rejected -y. A separate adapter invoked the Python bindings. That run reached synthesis without a completed Classic result in the capture. The physical evidence in layouts uses the direct Tcl implementation. Version-specific commands were tested and corrected, including report_tns with no -max flag in the selected build. The separate split equivalence attempt stalled in equiv_simple. Both serialized generic exports passed the more controlled round-trip proof. Only the baseline had the additional independent generic comparison.

## Make the flow restartable

The initial concurrent runs exhausted resources and several functions were terminated. The baseline sweep was reduced to independent launches. The pre.odb checkpoint lets the router run in a fresh process, freeing placement and clock characterization memory. SPLIT experienced a crash in RepairAntennas. Its DEF contained a disconnected zero_ supply net. A restart first hit DRT-0305. Removing the empty placeholder after confirming no instance or boundary pins and omitting the crashing repair call allowed routing. This did not fix antenna ratios. Check the remaining violations in antenna.rpt. Future repair should start from a checkpoint with the empty net removed and insertion sites available before fillers. Verify timing and rerun physical checks after any diode or jumper edit.

## Observe convergence

Read the Number of violations lines in order. reports/diagnostic30 contains an early 30% attempt limited to iteration 1. The 2,250 router markers and 359 independent rule markers differ because the checks and shape grouping differ. The early KLayout comparison also had a reference-reader problem. Its extracted netlist combined VDD and VSS with signal labels, so those shapes were unsuitable regardless of the reference problem. reports/pin-access records a separate 45% experiment with explicit access processing, via-in-pin constraints and an iteration limit of 3. It ended at 238 router markers. These experiments use different iteration budgets. They cannot isolate the effect of pin access. Main comparison results use the completed runs where available.

## Verify the verification tool

The GDS was streamed from routed DEF and actual PDK cell geometry. The independent Magic path uses a source-built executable after an older binary rejected the PDK and a relocated newer binary crashed. Netgen compares the extracted hierarchy against SPICE masters instantiated by OpenROAD's physical CDL connectivity. The KLayout deck originally simplified the X-prefixed MOS subcircuits into an empty reference. The second reader input represents the same transistor instances as M primitives, converts dimensions to SI units and preserves model names. No class equivalence or device removal is introduced to force agreement. Cross-check the two verdicts. Inspect logs whenever tools disagree.

## Understand the SDF failure

Icarus reports unsupported timing checks and undriven delayed signals in the PDK timing models. Sampling the annotated design returned unknown outputs at the first edge. Functional models can pass the same vectors. Report timing simulation as unsuccessful and use extracted STA for static evidence. Revalidate annotation coverage and cell model compatibility before attempting a timing-simulation claim.
