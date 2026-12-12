#!/usr/bin/env bash
# American spellings only: every tracked text file but the saga record
# (append-only), this script (its self-test samples are British) and
# scripts/british.txt (the British forms, one
# extended regex per line, matched as whole words in any case). Each
# hit prints file:line:word. --self-test checks the patterns first.
#   scripts/check-spelling.sh [--self-test]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
pat="$root/scripts/british.txt"
scan() { grep -I -n -o -i -w -E -f "$pat" "$@" || true; }
if [ "${1:-}" = --self-test ]; then
  bad="colour behaviour centre grey catalogue programme licence modelled labelling fulfil whilst artefact normalise initialisation analysed"
  good="color behavior center gray catalog program license modeled labeling fulfill while artifact normalize initialization analyzed model label"
  for w in $bad; do [ -n "$(echo "$w" | scan)" ] || die "self-test: '$w' not caught"; done
  for w in $good; do [ -z "$(echo "$w" | scan)" ] || die "self-test: '$w' caught"; done
  echo "check-spelling: self-test ok"; exit 0
fi
cd "$root"
files=()
while IFS= read -r f; do
  case "$f" in .agentrail/*|.agentrail-archive/*|scripts/british.txt|scripts/check-spelling.sh) continue ;; esac
  [ -f "$f" ] && files+=("$f")
done < <(git ls-files --cached --others --exclude-standard)
hits="$(scan ${files[@]+"${files[@]}"})"
[ -z "$hits" ] || { printf '%s\n' "$hits"; die "British spellings above: use the American forms"; }
echo "check-spelling: ok (${#files[@]} files)"
