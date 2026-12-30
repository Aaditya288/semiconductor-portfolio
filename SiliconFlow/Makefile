SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
export PDK_ROOT ?= $(HOME)/.volare
export HD ?= $(PDK_ROOT)/sky130A/libs.ref/sky130_fd_sc_hd
export LIB ?= $(HD)/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
P=layouts/base_20_45
.PHONY: test synth gates formal physical sta drc lvs ppa audit classic stream render verify
test:
	mkdir -p results reports
	bash scripts/test.sh 2>&1 | tee reports/test.log
	test "$$(grep -c '^PASS 14100 cycles' reports/test.log)" = 2
synth: test
	bash synthesis/run.sh
gates: synth
	bash verification/gates.sh 2>&1 | tee reports/gates.log
formal: synth
	timeout 180 bash verification/roundtrip.sh
	timeout 180 bash verification/formal.sh base
physical: gates
	bash scripts/physical.sh base 20 45
	$(MAKE) stream
stream:
	python3 scripts/stream.py $(P) | tee $(P)/stream.log
render:
	python3 scripts/clock.py $(P)
	python3 scripts/render.py $(P)
sta:
	bash scripts/sweep.sh
	NETLIST=$(P)/final.v SPEF=$(P)/final.spef sta -exit sta/check.tcl >reports/poststa.log 2>&1
	! grep -i '^Error' reports/poststa.log
drc:
	bash verification/drc.sh $(P) | tee $(P)/drc-summary.log
lvs:
	bash verification/lvs.sh $(P)
ppa:
	bash scripts/sweep.sh
	python3 experiments/extract.py
	python3 experiments/plot.py
classic:
	openlane --manual-pdk --pdk sky130A openlane/config.json
verify:
	python3 scripts/audit.py
audit: verify
	sha256sum -c MANIFEST.sha256
.PHONY: netgen corners postgate
netgen:
	bash verification/magic.sh $(P)
corners:
	bash sta/corners.sh $(P)
postgate:
	bash verification/postgate.sh $(P)
