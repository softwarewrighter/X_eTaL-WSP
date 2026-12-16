#!/usr/bin/env bash
# Run an experiment's long program offline and record it:
# experiments/NN-slug/rec/PROG.xtl, run from rec/ under --seed 1
# (scripts/xt). Its output goes to rec/PROG.log after a header naming
# the program, the pin, the machine and the time, and a footer with
# the seconds taken. If rec/PROG.awk exists, rec/PROG.summary is made
# from the log by it. Commit the log and summary with the program;
# the gate checks them (scripts/check-records.sh), not the run.
#   scripts/record.sh NN|slug PROG
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
usage='usage: record.sh NN|slug PROG'
e="$("$root/scripts/experiments.sh" find "${1:?$usage}")"
p="${2:?$usage}"; p="${p%.xtl}"
d="$root/$e/rec"
[ -f "$d/$p.xtl" ] || die "no $e/rec/$p.xtl"
"$root/scripts/toolchain.sh" >/dev/null
log="$d/$p.log"
start=$(date +%s)
{
  echo "# $e/rec/$p.xtl, --seed 1"
  echo "# X_eTaL-ML $(cut -c1-7 "$root/XETAL_ML_COMMIT"), X_eTaL $(cut -c1-7 "$root/work/xetal-ml/XETAL_COMMIT"), X_eTaL-libraries $(cut -c1-7 "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")"
  echo "# $(uname -sm), $(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$log.part"
( cd "$d" && "$root/scripts/xt" run "$p.xtl" ) >> "$log.part"
echo "# $(( $(date +%s) - start )) s" >> "$log.part"
mv "$log.part" "$log"
if [ -f "$d/$p.awk" ]; then awk -f "$d/$p.awk" "$log" > "$d/$p.summary"; fi
echo "record: $e/rec/$p.log$([ -f "$d/$p.awk" ] && echo " and $p.summary")"
