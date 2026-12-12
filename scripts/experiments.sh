#!/usr/bin/env bash
# The experiments, experiments/NN-slug/: NN-slug.xtl (and any other
# programs), reg/ baselines, README.md with a "Class:" line naming one
# of the reproduction classes of docs/plan.md.
#   scripts/experiments.sh list          # NN-slug, one per line
#   scripts/experiments.sh find 05       # experiments/05-slug (by number or slug)
#   scripts/experiments.sh check         # each is complete
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
list() { for d in "$root"/experiments/[0-9][0-9]-*/; do [ -d "$d" ] && basename "$d"; done; return 0; }
case "${1:-list}" in
  list) list ;;
  find)
    want="${2:?usage: experiments.sh find NN|slug}"
    hit="$(list | grep -E "^($want-|[0-9][0-9]-$want\$|$want\$)" || true)"
    [ -n "$hit" ] && [ "$(printf '%s\n' "$hit" | wc -l | tr -d ' ')" = 1 ] || die "no single experiment '$want'"
    echo "experiments/$hit" ;;
  check)
    fail=0
    for e in $(list); do
      d="$root/experiments/$e"
      [[ "$e" =~ ^[0-9][0-9]-[a-z0-9-]+$ ]] || { echo "experiments: $e: a name is NN-slug" >&2; fail=1; }
      [ -f "$d/$e.xtl" ] || { echo "experiments: $e/$e.xtl missing" >&2; fail=1; }
      grep -qE '^Class: \*\*(exact|numerical|conceptual|extension|negative)\*\*' "$d/README.md" 2>/dev/null \
        || { echo "experiments: $e/README.md needs a line 'Class: **exact|numerical|conceptual|extension|negative**'" >&2; fail=1; }
    done
    exit $fail ;;
  *) die "usage: experiments.sh list|find|check" ;;
esac
