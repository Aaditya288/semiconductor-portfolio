# Reproduce in Linux or Windows

For lightweight work use Debian 13 amd64, Python 3.12, GNU Make, Bash and Icarus 12. On Windows, run PowerShell as administrator and use `wsl --install -d Debian`, reboot if asked, then open the Debian terminal. Confirm version with `cat /etc/os-release`. Put the extracted tree under ~/SiliconFlow instead of a synced drive. Use a path without spaces. On native Debian start here as well.

```bash
sudo apt-get update
sudo apt-get install -y make python3 python3-venv iverilog graphviz unzip curl ca-certificates git tcl8.6 tk8.6 libqt5charts5 libqt5widgets5t64 libqt5xml5t64 libqt5svg5 libqt5designer5 libqt5multimediawidgets5 libqt5printsupport5t64 libqt5sql5t64 libqt5opengl5t64 libpython3.13 libgomp1 libffi8 libgsl28
cd ~/SiliconFlow
make test
bash scripts/setup.sh
source scripts/activate.sh
make physical
make sta
make render
make drc
make lvs
make ppa
```

Allow 12–16 GB RAM and about 15 GB disk free as planning estimates. Run one physical job at a time. Several concurrent jobs were killed on the approximately 10 GB host. The enabled PDK tree occupied about 2.1 GB. Docker and Nix were absent. A GPU is unnecessary. The Python wheel pins target the tested CPython 3.12 environment. On a different distribution check availability of the interpreter and libraries first. Use uv to create a 3.12 venv with pip if necessary. Ubuntu package names can differ.

The setup script reconstructs the observed local-package approach. It assumes system GUI/runtime dependencies, downloads pinned Debian packages and an Ubuntu 22.04 OpenROAD binary, and extracts everything locally. It never replaces system libc. Debian pool files can rotate. If a file disappears use the same revision from Debian snapshot or a compatible system installation. Verify with ldd on .tools/usr/bin/openroad and .tools/usr/lib/klayout/klayout. Resolve any 'not found' libraries before continuing. These steps were assembled from individual setup commands, without a second clean-machine installation test. To use existing binaries skip setup and activation and export PDK_ROOT. The Makefile derives HD and LIB. For standalone shell scripts export them explicitly as in scripts/activate.sh. Set OMP_NUM_THREADS=1 to limit oversubscription.

## Pinned inputs

See reports/versions.log for observed versions, available Liberty corners and SHA-256 of the active library. SKY130A revision 0fe599b2afb6708d281543108caf8310912f54af was installed with Volare. Use sky130_fd_sc_hd in libs.ref, nominal tech LEF and TT 025C 1v80. The paths are case-sensitive. OpenROAD contains its own STA engine. A separate installed sta executable reports 2.6.0. KLayout Python 0.29.12 handles stream-out and rendering. Batch checking uses the 0.30.0 executable. The supplied ORFS platform Tcl files are frozen by the manifest.

## Optional tools

OpenLane Classic is a separate integration attempt. Use OpenLane 2.3.10 with its matching Python-enabled Yosys, OpenROAD, Magic, Netgen and KLayout environment. Run make classic. The standalone Debian Yosys 0.52 lacks -y. The optional openlane/adapter/yosys translates that invocation to Pyosys 0.58 for debugging only. It does not replace a compatible Classic toolchain. Reproduce the adapter attempt with
`REAL_YOSYS=$(which yosys) PATH=$PWD/openlane/adapter:$PATH openlane --manual-pdk --pdk sky130A openlane/config.json`.
The primary implementation uses direct Yosys and OpenROAD commands.

For the optional Magic extraction use Magic >=8.3.411 (8.3.703 tested for technology loading) and Netgen LVS 1.5.133 or newer. Older Magic 8.3.105 rejected the deck. Install compatible upstream builds on your own distribution. Run bash verification/netgen.sh layouts/base_20_45. The script expects netgen-lvs as the executable name.

## Failure behavior

Run make audit in an untouched copy first. It checks captured evidence and hashes. Regenerating logs alters hashes, even on passing runs. Use make verify for structural regression checks after regeneration. Keep an original archive. Tests exit nonzero on a mismatch, short vector file or missing simulator. Mapping requires the PDK, ABC and Graphviz. make gates runs the front end and mapped simulation. make formal checks the baseline generic export only. Physical implementation requires these dependencies and OpenROAD, followed by Python KLayout. make sta consumes the existing extracted baseline and reports violations, independent of tool execution success. DRC and LVS require a generated GDS and return nonzero on markers or mismatch. PPA reuses existing routed designs. Rerun a point with bash scripts/physical.sh base 20 30, base 20 60 or split 20 45 as three separate arguments. Back up that point before regenerating it. The workflow under .github runs the RTL regression only.

### Reproduce the successful standalone Magic path

The relocated Tcl-enabled binary loaded the technology but crashed during extraction. The working alternative used a source build of Magic 8.3.703 with the non-Tcl interface and Netgen LVS 1.5.133. Install build-essential, m4, tcsh, zlib1g-dev and netgen-lvs from your Linux distribution and run the following from the root after environment activation.

```bash
bash scripts/magic-build.sh
export MAGIC="$PWD/.tools/magic-local/bin/magic"
bash verification/magic.sh layouts/split_20_45
```

For this build commands are in verification/magic.cmd. The top-level netlist name should be alu. The decisive line is at the end of compare.log. A subcell match cannot establish the top-level result. verification/netgen.sh instead targets a working Tcl Magic installation. The full sequential runner expects the non-Tcl build via MAGIC. The make lvs target invokes KLayout independently. Use make netgen for the Magic path.
