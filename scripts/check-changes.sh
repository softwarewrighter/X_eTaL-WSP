#!/usr/bin/env bash
# CHANGES.md in the common form of the X_eTaL repositories: days as
# "## YYYY-MM-DD", newest first; under each, entries "- HH:MM `category`
# what changed", times newest first; categories only those the file's
# "Categories:" paragraph lists in backticks. --self-test checks the
# checker on good and bad samples.
#   scripts/check-changes.sh [--self-test] [FILE]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check() {
  awk '
    function bad(m) { print FILENAME ":" NR ": " m; err = 1 }
    /^Categories:/ { incat = 1 }
    incat { s = $0; while (match(s, /`[a-z]+`/)) { cats[substr(s, RSTART + 1, RLENGTH - 2)] = 1; s = substr(s, RSTART + RLENGTH) }
            if ($0 == "") incat = 0; next }
    /^## / { if ($0 !~ /^## [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) { bad("a day is ## YYYY-MM-DD"); next }
             d = substr($0, 4); if (day != "" && d >= day) bad("days newest first: " d " after " day); day = d; last = ""; next }
    /^- / { if (day == "") { bad("an entry before any day"); next }
            if ($0 !~ /^- [0-2][0-9]:[0-5][0-9] `[a-z]+` [^ ]/) { bad("an entry is - HH:MM `category` text"); next }
            t = substr($0, 3, 5); c = substr($0, 10); sub(/`.*/, "", c)
            if (!(c in cats)) bad("category `" c "` is not in the Categories paragraph")
            if (last != "" && t > last) bad("times newest first within a day: " t " after " last); last = t }
    END { if (length(cats) == 0) { print FILENAME ": no Categories: paragraph"; err = 1 } exit err }
  ' "$1"
}
if [ "${1:-}" = --self-test ]; then
  t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
  head='# Changes\n\nCategories: `feat` new, `docs` docs.\n\n'
  printf "$head"'## 2026-12-11\n\n- 10:00 `feat` b\n- 09:00 `docs` a\n\n## 2026-12-10\n\n- 23:59 `feat` c\n' > "$t/good"
  check "$t/good" >/dev/null || die "self-test: a good file failed"
  for b in '## 2026-12-11\n\n- 09:00 `feat` a\n- 10:00 `feat` b\n' '## 2026-12-10\n\n- 09:00 `feat` a\n\n## 2026-12-11\n\n- 09:00 `feat` b\n' \
           '## 2026-12-11\n\n- 09:00 `oops` a\n' '## 2026-12-11\n\n- 9:00 `feat` a\n' '## Dec 11\n'; do
    printf "$head$b" > "$t/bad"
    ! check "$t/bad" >/dev/null || die "self-test: a bad file passed: $b"
  done
  echo "check-changes: self-test ok"; exit 0
fi
check "${1:-$root/CHANGES.md}"
echo "check-changes: ok"
