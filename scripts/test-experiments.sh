#!/usr/bin/env bash
# Test the experiments (all, or those named by number or slug) with
# reg-rs: each experiment's reg/ is its data directory, and NAME.rgt
# runs NAME.xtl from there. See scripts/regtest.sh for what fails and
# XETAL_BLESS=1.
#   scripts/test-experiments.sh [NN|slug ...]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
. "$root/scripts/regtest.sh"
command -v reg-rs >/dev/null || die "reg-rs not found on PATH"
"$root/scripts/toolchain.sh" >/dev/null
[ "${XETAL_BLESS:-}" = 1 ] || "$root/scripts/experiments.sh" check
dirs=()
if [ $# -gt 0 ]; then for a in "$@"; do dirs+=("$("$root/scripts/experiments.sh" find "$a")"); done
else for e in $("$root/scripts/experiments.sh" list); do dirs+=("experiments/$e"); done; fi
xt=../../../scripts/xt
fail=0; n=0
for rel in ${dirs[@]+"${dirs[@]}"}; do
  d="$root/$rel"; n=$((n + 1)); mkdir -p "$d/reg"
  wanted=()
  for p in "$d"/*.xtl; do [ -e "$p" ] && wanted+=("$(basename "$p" .xtl)|$xt run ../$(basename "$p")|$p"); done
  regtest "$(basename "$d")" "$d/reg" ${wanted[@]+"${wanted[@]}"}
done
echo "test-experiments: $n experiment(s)$([ $fail = 0 ] && echo ', all passed' || echo ', FAILURES')"
exit $fail
