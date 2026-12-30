.PHONY: all test synth gate sky physical clean
all: gate
test:
	bash scripts/test.sh
synth: test
	bash scripts/synth.sh
gate: synth
	bash scripts/test.sh gate
sky: gate
	bash scripts/sky.sh
physical:
	librelane config.json
clean:
	rm -rf build
