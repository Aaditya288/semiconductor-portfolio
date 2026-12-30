set -euo pipefail
p=$1
python3 scripts/stream.py "$p" >"$p/stream.log" 2>&1
if [[ $p == layouts/base_20_45 ]]; then
  python3 scripts/render.py "$p" >>"$p/stream.log" 2>&1
  make sta >reports/sta-command.log 2>&1
fi
bash verification/drc.sh "$p" >"$p/drc-summary.log" 2>&1 || echo 'Check DRC log'
bash verification/lvs.sh "$p" >"$p/lvs-summary.log" 2>&1 || echo 'Check LVS log'
