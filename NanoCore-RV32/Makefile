.PHONY: all test single synth gates sky timing pictures diagrams
all: gates
test:
	python3 sim/test.py single pipe
single:
	python3 sim/test.py single
synth:
	sh synth/run.sh core pipeline
gates: test synth
	python3 sim/test.py net_single net_pipe
sky:
	sh synth/map.sh
timing: sky
	sh synth/sta.sh
pictures:
	python3 sim/waves.py
diagrams:
	dot -Tsvg docs/datapath.dot -o docs/datapath.svg
	dot -Tsvg docs/stages.dot -o docs/stages.svg
