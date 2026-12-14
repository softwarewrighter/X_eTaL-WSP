#!/usr/bin/env bash
# Run an experiment's programs (all, or the one named) as its tests do:
# from its reg/ directory (so relative paths match), through scripts/xt (--seed 1). --echo shows each
# statement before its output.
#   scripts/run-experiment.sh [--echo] NN|slug [program]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
echo=()
[ "${1:-}" = --echo ] && { echo=(--echo); shift; }
d="$root/$("$root/scripts/experiments.sh" find "${1:?usage: run-experiment.sh [--echo] NN|slug [program]}")"
if [ -n "${2:-}" ]; then progs=("${2%.xtl}.xtl"); else progs=(); for p in "$d"/*.xtl; do progs+=("$(basename "$p")"); done; fi
for p in "${progs[@]}"; do
  [ ${#progs[@]} -gt 1 ] && echo "== $(basename "$d")/$p"
  mkdir -p "$d/reg"; (cd "$d/reg" && "$root/scripts/xt" run ${echo[@]+"${echo[@]}"} "../$p")
done
