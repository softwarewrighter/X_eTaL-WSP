# Shared by test-libs.sh and test-experiments.sh (source it): check one
# reg-rs data directory against the baselines it should have.
#   regtest LABEL DIR WANTED...   each WANTED is "test|command|program"
# A baseline missing, or left over from a program that is gone, fails;
# so does a command that differs from the one wanted, and any FAIL line
# (a failed Check) in an output, unless its program says
# "# shows failures". XETAL_BLESS=1 creates missing baselines and
# rebases the rest (review the diff!). Sets fail=1 on a failure.
regtest() {
  local label="$1" dir="$2"; shift 2
  local w t cmd prog r
  export REG_RS_DATA_DIR="$dir"
  ( cd "$dir"
    local bad=0
    for w in "$@"; do
      IFS='|' read -r t cmd prog <<<"$w"
      if [ ! -f "$t.rgt" ]; then
        if [ "${XETAL_BLESS:-}" = 1 ]; then rm -f "$t".tdb*; reg-rs create -t "$t" -c "$cmd" >/dev/null; echo "created: $label/$t"
        else echo "FAIL: $label/$t: no baseline $t.rgt (XETAL_BLESS=1 to create; review it)"; bad=1; fi
      elif ! grep -qF "command = \"$cmd\"" "$t.rgt"; then
        echo "FAIL: $label/$t: $t.rgt does not run '$cmd'"; bad=1
      fi
    done
    for r in *.rgt; do
      [ -e "$r" ] || continue
      printf '%s\n' "$@" | grep -q "^${r%.rgt}|" || { echo "FAIL: $label/${r%.rgt}: $r has no program (remove it)"; bad=1; }
    done
    if [ "${XETAL_BLESS:-}" = 1 ]; then
      reg-rs run -q -p .rgt >/dev/null 2>&1 || true
      reg-rs rebase -p .rgt >/dev/null 2>&1
      echo "blessed: $label"
    elif reg-rs run -q -p .rgt >/dev/null 2>&1; then
      echo "ok: $label ($(ls ./*.rgt | wc -l | tr -d ' ') baselines)"
    else
      echo "FAIL: $label"; reg-rs run -vv -p .rgt || true; bad=1
    fi
    for w in "$@"; do
      IFS='|' read -r t cmd prog <<<"$w"
      [ -f "$t.out" ] && grep -q '^FAIL' "$t.out" || continue
      [ -n "$prog" ] && grep -q '# shows failures' "$prog" && continue
      echo "FAIL: $label/$t: a check failed:"; grep '^FAIL' "$t.out"; bad=1
    done
    exit $bad ) || fail=1
}
