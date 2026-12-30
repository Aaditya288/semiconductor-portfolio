# Reading a timing path

The single primary clock core is tied to clk. The default period is 20 ns. The timing sweep changes CLOCK_PERIOD. All times below are ns. The interface is a hypothetical neighbouring synchronous block. Clock transition is 0.10, input data transition 0.15, external input arrival 0.30 to 2.00 and output delay −0.15 to 2.00. The negative minimum reserves 0.15 of external hold. Each output drives 0.03 pF. The global transition target is 1.5 and fanout target 16. Library limits can be tighter. Setup uncertainty is 0.25 and hold uncertainty 0.08. These are educational budgets, without measured board or package data. No asynchronous inputs, exceptions or multicycle paths are defined. The simulation driver changes inputs well before rising edges. It checks logic and does not emulate these I/O budgets.

Setup slack = capture edge + capture clock latency − setup − uncertainty − latest data arrival, with clock reconvergence corrections where applicable. Hold slack = earliest arrival − minimum required arrival. Positive slack is margin. A negative value is a violation. Use the worst signed slack to show positive margin and min(0, worst setup slack) for the negative-only WNS column. TNS is the sum of negative setup endpoint slack. reports/timing.csv counts failing endpoints from separate min and max lists, limited to 500 paths with a single clock and fewer than 500 endpoints.

## Example trace at 20 ns

Open layouts/base_20_45/flow.log and search for STAGE synth. The setup path begins at _7246_ and ends at _7211_. Arrival 12.3678 gives slack 7.3362 because the required time is 19.7040. In reports/paths.csv the original launch Q delay is 3.4457 ns. High fanout and load hurt this stage. With placement and repair the Q delay falls to 0.3353 and setup slack grows to 10.6721. The timing change includes gate resizing, buffering and new wire estimates, so it cannot be attributed to placement distance alone.

After CTS the y[0] launch clock reaches the flip-flop at 0.3914. Add 0.3361 clock-to-Q, about 8.6830 logic delay and 0.0079 interconnect from rounded timing increments to get 9.4184. The receiving clock arrives at 20.4027 for this path. This pair has about +0.0113 ns capture-minus-launch skew. The separate report_clock_skew summary uses a different pair and includes uncertainty. Its displayed 0.29 ns includes 0.25 ns uncertainty. Use full_clock_expanded to separate these quantities. The path includes buffered operand distribution, arithmetic logic and output selection. The zero-flag cone can be costly because all output bits contribute.

A min slack of 0.0151 after CTS leaves only 15.1 ps. OpenROAD repaired hold paths but two clock-buffer outputs remain above fanout 16. Meeting setup and hold in one model cannot establish closure across PVT or validate connectivity. In particular, extraction on a layout with shorts models the router's intended nets. Such a report is a diagnostic only.

## Evidence

- reports/paths.csv separates clock-to-Q and the alternating gate output and sink input increments on the baseline register path. Rounding can shift the sum slightly. The last three columns count rows in maximum slew, capacitance and fanout violation tables.
- reports/timing.csv summarizes signed slack, setup TNS, endpoint counts, startpoint, endpoint, arrival and design area for each available stage. The synthesis utilization readout before creating rows has no physical meaning.
- reports/standalone.log is the independent nominal post-map STA invocation. Use raw full path reports when checking a number. Hold and setup usually involve different paths.
- A propagated clock uses real clock buffer and net delays. A placement estimate uses approximate wiring. A routed SPEF carries resistance and capacitance from specific geometry. All still depend on the extraction rules and library.

## Extracted baseline result

The launch clock reaches _7246_/CLK at 0.5099 ns. The next 0.3536 ns is clock-to-Q, followed by approximately 11.4187 ns of cell arcs and 0.0362 ns of explicit wire increments ending at _7211_/D. The reported data arrival is 12.3182 ns. Rounded arc sums differ by 0.0002 ns. Wire capacitance also changes the output delay of driving cells, so adding only explicit wire increments understates the cost of routing.

The shortest reported path starts at synchronous rst and ends at _7282_/D. Early arrival is about 0.50 ns against 0.67 required. The −0.1770 ns violation is consistent with the extracted standalone report. Repeating at 40 ns leaves this deficit unchanged. Delay this data branch near the endpoint and recheck setup and hold at all corners. No reset exception is justified.

|Library with the same nominal SPEF|Base setup / hold ns|Split setup / hold ns|
|---|---:|---:|
|TT 25 °C 1.80 V|7.9632 / −0.1770|9.4666 / 0.1655|
|FF −40 °C 1.95 V|12.3587 / −0.0580|13.3501 / 0.1834|
|SS 100 °C 1.60 V|−3.5760 / −0.3738|0.0860 / 0.2337|

These are separate OpenSTA replays at 20 ns. Open the files named after each library under the two 45% layout folders. Wire RC, I/O budgets and uncertainty are fixed. There is no variation derating or independent RC corner sweep. A positive 86 ps in SS leaves little margin for other effects.
