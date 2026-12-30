# Debug notebook

## A false failure in UVM

The [first smoke log](../results/debug_initial.log) recorded 11 END errors across 12 commands. At time 125 the first copy completed. At 185 the monitor reported a 64-word completion. Even at one accepted beat every clock, a single port needs 128 beats. Six clocks cannot be enough.

The monitor set active when start was high, then tested done on that same rising edge. Nonblocking assignments in the DUT take effect later. The old sticky done was still visible. The observer closed the new command immediately, then ignored its traffic. The fix in uvm/top.sv excludes the start sample from the completion path. The scoreboard still demands exactly 12 commands and checks count, ordering, payload, interrupt and address. The final sequence also forces all six size/IRQ combinations. Compare [final smoke](../results/smoke.log).

## Controlled RTL bugs

See [matrix](../reports/bugs.md). Each experiment compiles one replacement from tests/mutations.py against the same vectors. Matching the expected fatal tag prevents a compiler error or timeout from masquerading as detection. The reset mutant uses case inequality so the first reset also works from an unknown state. This is a simulation experiment. Snapshot files are in tests/mutants, regenerated copies live under build/ and never enter synthesis.

For the stall defect, open results/stall.log. The first divergent case is slow_write. A denied write still changes dp. The next sample differs from the saved address, which trips STABILITY even before memory accepts the wrong address. To inspect locally after make regression, run the following from the repository root in a scratch copy. The wave option overwrites the baseline VCD, which make sim regenerates.

    vvp build/stall +wave
    gtkwave results/dma.vcd

Focus on the first mismatch. Check whether the driver set inputs before the edge, whether reset intervened and whether the oracle counted an accepted beat. Only then change RTL.
