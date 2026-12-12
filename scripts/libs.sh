#!/usr/bin/env bash
# The libraries, libs/<Name>/: src/<Name>.xtl (and/or <Name>.xtlm, and
# nothing else), tests/ (reg-rs: *.xtl, their NAME.rgt baselines,
# types.rgt pinning the exports' types, demo-D.rgt per demo), demos/,
# docs/README.md (the reference: every export named) and README.md.
# A library's line 1 is "## Name: summary"; its header holds the import
# line '"alias:" u_se< "Name"'.
#   scripts/libs.sh list     # names, one per line
#   scripts/libs.sh table    # name, alias, summary
#   scripts/libs.sh check    # each library complete and well-formed
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
names() { for d in "$root"/libs/*/; do [ -d "$d" ] && basename "$d"; done; return 0; }
source_of() { local s="$root/libs/$1/src"; if [ -f "$s/$1.xtl" ]; then echo "$s/$1.xtl"; elif [ -f "$s/$1.xtlm" ]; then echo "$s/$1.xtlm"; fi; }
summary_of() { head -1 "$1" | sed -n "s/^##* $2: //p"; }
alias_of() { grep -oE "\"[a-z]+:\" u_se< \"$2\"" "$1" | head -1 | cut -d'"' -f2; }
check() {
  local fail=0 n d s a e
  err() { echo "libs: $*" >&2; fail=1; }
  for n in $(names); do
    d="$root/libs/$n"
    [[ "$n" =~ ^[A-Z][A-Za-z0-9]*$ ]] || err "libs/$n: a library name is UpperCamel"
    [ ! -f "$root/work/xetal/lib/$n.xtl" ] || err "libs/$n: named like the standard library $n"
    s="$(source_of "$n")"
    [ -n "$s" ] || { err "libs/$n/src: no $n.xtl or $n.xtlm"; continue; }
    for e in "$d"/src/*; do case "$(basename "$e")" in "$n.xtl"|"$n.xtlm") ;; *) err "libs/$n/src: only $n.xtl and $n.xtlm belong here, not $(basename "$e")" ;; esac; done
    [ -n "$(summary_of "$s" "$n")" ] || err "libs/$n/src: line 1 must be '## $n: what it is'"
    a="$(alias_of "$s" "$n")"
    [ -n "$a" ] || err "libs/$n/src: no import line '\"x:\" u_se< \"$n\"' in its header"
    [ -f "$d/README.md" ] || err "libs/$n/README.md: missing"
    ls "$d"/tests/*.xtl >/dev/null 2>&1 || err "libs/$n/tests: no test programs"
    ls "$d"/demos/*.xtl >/dev/null 2>&1 || err "libs/$n/demos: no demo programs"
    if [ ! -f "$d/docs/README.md" ]; then err "libs/$n/docs/README.md: missing"
    elif [ -f "$d/tests/types.out" ]; then
      for e in $(sed -n 's/^[lm]:\([^ ]*\) :.*/\1/p' "$d/tests/types.out"); do
        grep -qF "$a$e" "$d/docs/README.md" || err "libs/$n/docs/README.md: export $a$e not documented"
      done
    fi
  done
  return $fail
}
case "${1:-list}" in
  list) names ;;
  table) for n in $(names); do s="$(source_of "$n")"; printf '%s\t%s\t%s\n' "$n" "$(alias_of "$s" "$n")" "$(summary_of "$s" "$n")"; done ;;
  check) check ;;
  *) die "usage: libs.sh list|table|check" ;;
esac
