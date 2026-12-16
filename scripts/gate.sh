#!/usr/bin/env bash
# The gate: the toolchain at the pin, the templates, every library
# (layout, baselines, doc examples) and experiment (layout, baselines),
# no Python, Ruby or JavaScript, American spelling, CHANGES.md's form,
# ASCII-only markdown.
#   scripts/gate.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
cd "$root"
step() { printf '==> %s\n' "$*"; }
step "the toolchain";     scripts/check-toolchain.sh
step "the templates";     scripts/selftest.sh
step "the libraries";     scripts/test-libs.sh; scripts/doc-test.sh
step "the experiments";   scripts/test-experiments.sh; scripts/check-records.sh
step "languages";         scripts/check-languages.sh
step "spelling";          scripts/check-spelling.sh --self-test; scripts/check-spelling.sh
step "changes";           scripts/check-changes.sh --self-test; scripts/check-changes.sh
step "markdown";          scripts/check-markdown.sh
echo "gate: ok"
