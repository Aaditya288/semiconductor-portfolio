# Execution map

Use openroad/flow.tcl for the direct implementation and openlane/config.json for the optional Classic integration. Stage checkpoints are in layouts/<architecture>_<period>_<utilization>. Keep failed and interrupted logs to distinguish attempts. Do not merge metrics from different runs. Source scripts/activate.sh or export PDK_ROOT, HD and LIB before invoking a shell script by hand.

|Command|Meaning|
|---|---|
|bash scripts/test.sh|Generate the independent edge oracle, compile, run and dump VCD|
|bash synthesis/run.sh|Elaborate and map each design|
|bash verification/gates.sh|Zero-delay regression using the PDK cells|
|bash verification/formal.sh base|Generic baseline equivalence|
|bash verification/roundtrip.sh|Both generic exports checked against resynthesis|
|bash scripts/physical.sh base 20 45|Direct implementation, one thread|
|bash scripts/resume.sh layouts/split_20_45|Restore CTS DEF and restart global routing|
|bash scripts/retry.sh layouts/base_20_60|Restart global routing using a pre-route database|
|bash scripts/bounded.sh layouts/base_20_30|Short diagnostic reroute from a saved database|
|bash scripts/tuned.sh layouts/base_20_45 /tmp/tuned|Explicit pin-access experiment with a bounded router|
|bash scripts/finish.sh layouts/base_20_45|Stream, render, sweep and invoke checks. Inspect individual check logs and statuses|
|bash sta/corners.sh|Reanalyze the baseline netlist using three libraries with one SPEF|
|bash verification/postgate.sh|Simulate the routed logical netlist without delay|
|bash verification/sdf.sh|Attempt timing annotation. Review simulator support and warnings|
|python3 sta/metrics.py|Rebuild the baseline path breakdown|
|make ppa|Rebuild clock sweep and comparison from available checkpoints|

A bounded router can leave shorts, spacing errors and antenna problems. It is useful for debugging, never evidence of clean routing. Check return codes, raw log tails and artifact times when restarting. A previous file can survive a failed command. For a fresh campaign start in a copy with empty layouts and reports directories.

### Captured full-route commands

Use a separate output directory for each checkpoint replay. The repository includes the retained files from each run. The two full.log runs used the following commands or their equivalent environment variable expansions.

```bash
bash scripts/full.sh layouts/base_20_45 replay/base_20_45
bash scripts/full.sh layouts/base_20_30 replay/base_20_30
bash scripts/retry.sh layouts/base_20_60
bash scripts/resume.sh layouts/split_20_45
```

The first pair uses five threads, the 60% restore uses two, and the split restore uses one. The retained pre.odb files include taps and fillers. To refresh a point use a clean copy. Keep only the intended final route log per point alongside flow.log because the extractor takes the last matching stage in its configured log order. Stream with python3 scripts/stream.py followed by the run directory, then run the DRC, Magic and KLayout scripts against that directory. Use verification/lvs_metrics.py on the same directory after KLayout even if the comparison reports mismatch. scripts/finish.sh captures failures so both checks can run. Use make drc and make lvs individually to propagate their exit status.
