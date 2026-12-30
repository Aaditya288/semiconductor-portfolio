.PHONY: all regression sim synth formal lint uvm audit
export PYTHONPATH := .
export SEEDS ?= 17 73 2027
VERILATOR ?= verilator-cli
export VERILATOR
all: regression synth formal
sim:
	python3 scripts/run.py
regression:
	python3 scripts/run.py --bugs
synth:
	yosys -p 'read_verilog -sv rtl/dma.sv; synth -top dma; stat' > reports/synth.log 2>&1
	tail -22 reports/synth.log
formal:
	yosys -s formal/bmc.ys > reports/formal.log 2>&1
	grep SUCCESS reports/formal.log
	yosys -s formal/reach.ys > reports/reach.log 2>&1
	grep 'model found:' reports/reach.log
lint:
	$(VERILATOR) --lint-only --assert rtl/dma.sv verification/properties.sv > reports/lint.log 2>&1
uvm:
	bash scripts/uvm.sh
audit: all lint uvm
	python3 scripts/status.py
