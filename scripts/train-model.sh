#!/usr/bin/env bash
# Train a model offline: models/NAME/train.xtl, run in its directory
# under --seed 1 (scripts/xt). It writes its weights and rec/result.txt;
# its output goes to rec/train.log, after a header naming the program,
# the pin, the machine and the time. Commit all of them together.
#   scripts/train-model.sh NAME
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
name="${1:?usage: train-model.sh NAME}"
d="$root/models/$name"
[ -f "$d/train.xtl" ] || die "no models/$name/train.xtl"
"$root/scripts/toolchain.sh" >/dev/null
mkdir -p "$d/rec"
log="$d/rec/train.log"
start=$(date +%s)
{
  echo "# models/$name/train.xtl, --seed 1"
  echo "# X_eTaL-ML $(cut -c1-7 "$root/XETAL_ML_COMMIT"), X_eTaL $(cut -c1-7 "$root/work/xetal-ml/XETAL_COMMIT"), X_eTaL-libraries $(cut -c1-7 "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")"
  echo "# $(uname -sm), $(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$log"
( cd "$d" && "$root/scripts/xt" run train.xtl ) | tee -a "$log"
echo "# $(( $(date +%s) - start )) s" >> "$log"
echo "train-model: models/$name (rec/train.log)"
