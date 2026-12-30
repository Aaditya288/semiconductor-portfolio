# Scope and open issues

- This educational SKY130A block has no production signoff, fabrication, pads, ESD network, scan insertion or silicon measurements.
- The baseline misses extracted hold, including at 25 MHz. A 100 MHz baseline also misses setup. SPLIT passes the selected library replays but still has antenna, fanout and conflicting LVS results. Fix and rerun these checks before any clean-layout claim.
- KLayout DRC uses the installed deck defaults. FEOL, density and full foundry rules are not covered. OpenROAD warns about unsupported LEF58 enclosure statements and power pin track centers. The enabled DRC result only covers the listed checks.
- Timing simulation failed with Icarus. Generic proof and zero-delay simulation have different scopes. The standalone split proof is inconclusive. The testbench covers the module interface, without a ready signal or external memory.
- OpenLane Classic did not finish. Direct OpenROAD runs used restarts and different thread counts. See physical_design/README.md and docs/DEBUGGING.md. During the workspace restart the project files survived. Tools were reinstalled for the two remaining LVS comparisons. The same PDK revision and saved references were used. The entire installer and remote CI have not been replayed on a clean machine.
- Raw logs contain environment-specific absolute paths. Use the generators to recreate them locally. The archive excludes installed tools, intermediate Magic .ext files, simulator executables and temporary OpenLane work trees. It retains the direct physical snapshots and verification evidence.
