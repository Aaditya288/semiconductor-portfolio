# SKY130 implementation handoff • unverified

The actual [launch log](attempt.log) records exit 127. LibreLane was unavailable. OpenROAD and a complete local SKY130 PDK were absent. The timing library used by make sky contains no routing geometry.

1. Use the [LibreLane installation guide](https://librelane.readthedocs.io/en/stable/getting_started/) and enter a supported environment with the Classic flow and SKY130A PDK support. Check the [configuration tutorial](https://librelane.readthedocs.io/en/stable/getting_started/newcomers/index.html) and [PDK setup](https://librelane.readthedocs.io/en/stable/usage/about_pdks.html).
2. From the repository root run `librelane --version` and `make physical`. This invokes `librelane config.json`. Record tool and PDK revisions with the run. The root JSON parses locally. Its flow schema and execution remain untested.
3. The starting targets are 20 ns, 30% core utilization and sky130_fd_sc_hd. The flow generates its own constraints. Compare these with scripts/sta.tcl before comparing timing. Check for unconstrained endpoints.
4. Inspect pin distribution and power grid after floorplanning. The core has 773 signal bits including the clock. If placement is pin limited, expand the floorplan or design a narrower buffered interface and repeat verification. Review utilization, congestion and clock skew before routing.
5. Archive the run’s DEF, routed GDS, extracted parasitics, post-route setup and hold reports across corners, DRC, antenna and LVS results. Check actual violation counts before claiming closure.

This is a core without pads, memory hierarchy or a package. No floorplan, placement, clock tree, routing, extracted timing, DRC, LVS or GDS is included.
