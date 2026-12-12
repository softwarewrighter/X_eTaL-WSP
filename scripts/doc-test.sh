#!/usr/bin/env bash
# Run every ## >> example in this repository's libraries (xetal doc
# --test), or in the named ones: each must print what its doc comment
# says it prints.
#   scripts/doc-test.sh [Name...]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
files=()
if [ $# -gt 0 ]; then for name in "$@"; do files+=(libs/"$name"/src/*.xtl libs/"$name"/src/*.xtlm); done
else files=(libs/*/src/*.xtl libs/*/src/*.xtlm); fi
n=0
for f in "${files[@]}"; do
  [ -e "$f" ] || continue
  report="$("$root/scripts/xt" doc --test "$f" 2>&1)" || { echo "$report"; die "FAIL $f"; }
  n=$((n + $(printf '%s\n' "$report" | grep -c ' \.\.\. ok$' || true)))
done
echo "doc-test: ok ($n examples)"
