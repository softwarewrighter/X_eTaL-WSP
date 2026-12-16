#!/usr/bin/env bash
# The recorded runs (scripts/record.sh): every experiments/*/rec/P.xtl
# has a complete log, P.log (its header names the program, the pin and
# the machine, and its last line is the seconds taken), and where
# P.awk exists, P.summary is what P.awk makes of P.log. The pin a
# record was made at is reported; a record at an older pin is not an
# error (re-record it when its numbers matter).
#   scripts/check-records.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
fail=0; n=0
pin="$(cut -c1-7 "$root/XETAL_ML_COMMIT")"
for x in "$root"/experiments/*/rec/*.xtl; do
  [ -e "$x" ] || continue
  n=$((n + 1))
  d="$(dirname "$x")"; p="$(basename "$x" .xtl)"; rel="${d#"$root"/}/$p"
  log="$d/$p.log"
  if [ ! -f "$log" ]; then echo "check-records: $rel.log missing (scripts/record.sh)" >&2; fail=1; continue; fi
  [ "$(sed -n 1p "$log")" = "# ${rel}.xtl, --seed 1" ] || { echo "check-records: $rel.log: header does not name $rel.xtl" >&2; fail=1; }
  sed -n 2p "$log" | grep -q '^# X_eTaL-ML [0-9a-f]\{7\}, X_eTaL [0-9a-f]\{7\}, X_eTaL-libraries [0-9a-f]\{7\}$' || { echo "check-records: $rel.log: no pin line" >&2; fail=1; }
  tail -n 1 "$log" | grep -q '^# [0-9][0-9]* s$' || { echo "check-records: $rel.log: incomplete (no closing time)" >&2; fail=1; }
  grep -q '^error' "$log" && { echo "check-records: $rel.log: the run reported an error" >&2; fail=1; }
  at="$(sed -n 2p "$log" | awk '{print $3}' | tr -d ,)"
  [ "$at" = "$pin" ] || echo "check-records: note: $rel.log was recorded at X_eTaL-ML $at, the pin is $pin"
  if [ -f "$d/$p.awk" ]; then
    if ! awk -f "$d/$p.awk" "$log" | cmp -s - "$d/$p.summary"; then
      echo "check-records: $rel.summary is not what $p.awk makes of $p.log" >&2; fail=1
    fi
  fi
done
[ $fail = 0 ] && echo "check-records: ok ($n record(s))"
exit $fail
