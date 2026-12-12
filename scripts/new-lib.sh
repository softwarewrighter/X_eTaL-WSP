#!/usr/bin/env bash
# Start a library from templates/Library: libs/Name/ with its README,
# src/Name.xtl, docs/README.md, a demo and a test, and its baselines
# created (review them).
#   scripts/new-lib.sh Name alias: "what it is"
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
usage='usage: new-lib.sh Name alias: "what it is"'
name="${1:?$usage}"; alias="${2:?$usage}"; summary="${3:?$usage}"
[[ "$name" =~ ^[A-Z][A-Za-z0-9]*$ ]] || die "a library name is UpperCamel"
[[ "$alias" =~ ^[a-z]+:$ ]] || die "an alias is lowercase letters and a colon (mo:)"
[ ! -e "$root/libs/$name" ] || die "libs/$name exists"
[ ! -e "$root/work/xetal/lib/$name.xtl" ] || die "$name is a standard library"
mkdir -p "$root/libs"
cp -R "$root/templates/Library" "$root/libs/$name"
mv "$root/libs/$name/src/__NAME__.xtl" "$root/libs/$name/src/$name.xtl"
esc="$(printf '%s' "$summary" | sed 's/[&|\\]/\\&/g')"
find "$root/libs/$name" -type f | while read -r f; do
  sed -i.bak -e "s|__NAME__|$name|g" -e "s|__ALIAS__|$alias|g" -e "s|__SUMMARY__|$esc|g" "$f" && rm -f "$f.bak"
done
XETAL_BLESS=1 "$root/scripts/test-libs.sh" "$name" >/dev/null
echo "new library: libs/$name/ (just test-lib $name)"
