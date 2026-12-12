#!/usr/bin/env bash
# Move the pin: the full SHA of a committed, pushed ref of ../X_eTaL-ML
# (default HEAD) into XETAL_ML_COMMIT, then fetch and build. X_eTaL and
# X_eTaL-libraries move with it. Commit XETAL_ML_COMMIT on its own,
# after just gate passes.
#   scripts/pin.sh [REF]
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
repo="${XETAL_ML_REPO:-$root/../X_eTaL-ML}"
sha="$(git -C "$repo" rev-parse --verify "${1:-HEAD}^{commit}")"
git -C "$repo" branch -r --contains "$sha" | grep -q . || echo "pin: warning: ${sha:0:7} is on no remote branch; a fresh clone will not find it" >&2
echo "$sha" > "$root/XETAL_ML_COMMIT"
"$root/scripts/toolchain.sh" >/dev/null
echo "pinned X_eTaL-ML ${sha:0:7}: $(git -C "$repo" log -1 --format=%s "$sha")"
echo "  X_eTaL $(cut -c1-7 "$root/work/xetal-ml/XETAL_COMMIT"), X_eTaL-libraries $(cut -c1-7 "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")"
echo "pin: now just gate, then commit XETAL_ML_COMMIT on its own" >&2
