SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
RTL := $(sort $(wildcard rtl/*.sv))
.PHONY: all sim synth clean dirs demo
all: sim synth demo
dirs:
	mkdir -p build results reports
sim: dirs
	bash scripts/run.sh | tee reports/simulation.log
	python3 scripts/timing.py
synth: dirs
	yosys -ql reports/yosys.log scripts/synth.ys
	for n in bridge subsystem; do dot -Tsvg results/$$n.dot -o results/$$n.svg; done
	cat reports/latches.txt reports/stat.txt
demo: dirs
	$(CC) -std=c11 -Wall -Wextra -Werror -fsyntax-only sw/demo.c
clean:
	rm -rf build
	rm -f results/*.vcd results/*.dot results/*.svg reports/*.log reports/*.txt

VERILATOR ?= verilator
.PHONY: lint
lint: dirs
	for top in soclink rv_adapter; do $(VERILATOR) --lint-only --top-module $$top $(RTL); done 2>&1 | tee reports/lint.log

.PHONY: mutations
mutations: dirs
	python3 scripts/mutations.py | tee reports/mutations.log
