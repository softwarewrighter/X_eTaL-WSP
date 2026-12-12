#!/usr/bin/env bash
# This repository uses no Python, Ruby or JavaScript (docs/plan.md, W1):
# no tracked file with such an extension, or a script whose first line
# names one of them.
#   scripts/check-languages.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
bad=""
while IFS= read -r f; do
  case "$f" in .agentrail/*) continue ;; esac
  case "$f" in
    *.py|*.pyw|*.rb|*.js|*.mjs|*.cjs|*.ts|*.jsx|*.tsx|*.ipynb|Gemfile|package.json|pyproject.toml|requirements*.txt) bad="$bad $f" ;;
    *) [ -f "$f" ] && head -c 120 "$f" 2>/dev/null | head -1 | grep -qE '^#!.*\b(python|ruby|node|deno)' && bad="$bad $f" ;;
  esac
done < <(git ls-files --cached --others --exclude-standard)
[ -z "$bad" ] || die "Python, Ruby or JavaScript here (docs/plan.md, W1):$bad"
echo "check-languages: ok"
