#!/usr/bin/env bash
# Test the libraries (all, or those named) with reg-rs; each library's
# tests/ is its data directory. Baselines: types.rgt (xt type of the
# source), NAME.rgt per tests/NAME.xtl, demo-D.rgt per demos/D.xtl, and
# for a macro library expand-NAME.rgt and expand-demo-D.rgt. See
# scripts/regtest.sh for what fails and XETAL_BLESS=1.
#   scripts/test-libs.sh [Name...]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
. "$root/scripts/regtest.sh"
command -v reg-rs >/dev/null || die "reg-rs not found on PATH"
"$root/scripts/toolchain.sh" >/dev/null
[ "${XETAL_BLESS:-}" = 1 ] || "$root/scripts/libs.sh" check
if [ $# -gt 0 ]; then names=("$@"); else names=(); for n in $("$root/scripts/libs.sh" list); do names+=("$n"); done; fi
xt=../../../scripts/xt
fail=0; n=0
for name in ${names[@]+"${names[@]}"}; do
  d="$root/libs/$name"
  [ -d "$d/src" ] || die "no library libs/$name"
  n=$((n + 1))
  src="$name.xtl"; [ -f "$d/src/$src" ] || src="$name.xtlm"
  wanted=("types|$xt type ../src/$src|")
  for p in "$d"/tests/*.xtl; do [ -e "$p" ] && wanted+=("$(basename "$p" .xtl)|$xt run $(basename "$p")|$p"); done
  for p in "$d"/demos/*.xtl; do [ -e "$p" ] && wanted+=("demo-$(basename "$p" .xtl)|$xt run ../demos/$(basename "$p")|$p"); done
  if [ -f "$d/src/$name.xtlm" ]; then
    for p in "$d"/tests/*.xtl; do [ -e "$p" ] && wanted+=("expand-$(basename "$p" .xtl)|$xt expand $(basename "$p")|$p"); done
    for p in "$d"/demos/*.xtl; do [ -e "$p" ] && wanted+=("expand-demo-$(basename "$p" .xtl)|$xt expand ../demos/$(basename "$p")|$p"); done
  fi
  regtest "$name" "$d/tests" "${wanted[@]}"
done
echo "test-libs: $n librar$([ $n = 1 ] && echo y || echo ies)$([ $fail = 0 ] && echo ', all passed' || echo ', FAILURES')"
exit $fail
