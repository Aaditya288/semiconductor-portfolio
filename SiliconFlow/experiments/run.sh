#!/bin/bash
# A sequential experiment. Use an empty results tree to avoid mixing runs.
set -euo pipefail
make gates
for spec in 'base 20 45' 'base 20 30' 'base 20 60' 'split 20 45'; do
  read -r d t u <<<"$spec"
  p=layouts/${d}_${t}_$u
  bash scripts/physical.sh "$d" "$t" "$u"
  bash scripts/finish.sh "$p"
  bash verification/magic.sh "$p"
done
make ppa
