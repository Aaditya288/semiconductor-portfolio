source "$PWD/.tools/venv/bin/activate"
export PATH="$PWD/.tools/usr/bin:$(python3 -c 'import sysconfig;print(sysconfig.get_paths()["purelib"])')/verilator/bin:$PATH"
export LD_LIBRARY_PATH="$PWD/.tools/usr/lib/x86_64-linux-gnu:$PWD/.tools/opt/or-tools/lib:$(uv python dir)/cpython-3.10.22-linux-x86_64-gnu/lib:${LD_LIBRARY_PATH:-}"
export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
export HD=$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd
export LIB=$HD/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
export RUBYLIB="$PWD/.tools/usr/lib/ruby/3.3.0:$PWD/.tools/usr/lib/x86_64-linux-gnu/ruby/3.3.0"
