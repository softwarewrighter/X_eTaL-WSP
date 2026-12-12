#!/usr/bin/env bash
# The templates and the test scripts, checked together: in a scratch
# root (symlinks to this repository's scripts, templates, pin and
# work/), make a library and an experiment from the templates, then
# run their baselines, their layout checks and the doc examples.
#   scripts/selftest.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
"$root/scripts/toolchain.sh" >/dev/null
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
for f in scripts templates work XETAL_ML_COMMIT target; do ln -s "$root/$f" "$t/$f"; done
(
  cd "$t"
  scripts/new-lib.sh Sample sa: "a sample library" >/dev/null
  scripts/new-experiment.sh 01 sample "A sample" "whether the template runs" >/dev/null
  scripts/libs.sh check
  scripts/test-libs.sh >/dev/null
  scripts/test-experiments.sh >/dev/null
  scripts/doc-test.sh >/dev/null
  grep -qx 'Experiment 01: A sample' experiments/01-sample/reg/01-sample.out || { echo "selftest: the experiment printed the wrong thing" >&2; exit 1; }
  grep -q '^ok$' libs/Sample/tests/basics.out || { echo "selftest: the library's check did not pass" >&2; exit 1; }
) || die "FAIL"
echo "selftest: ok (a library and an experiment from the templates)"
