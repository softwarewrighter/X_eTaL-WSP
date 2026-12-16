#!/usr/bin/env bash
# Get the toolchain at the one pin, XETAL_ML_COMMIT (docs/plan.md, W3):
# X_eTaL-ML at that commit in work/xetal-ml, then the X_eTaL and
# X_eTaL-libraries commits X_eTaL-ML pins (its XETAL_COMMIT and
# XETAL_LIBRARIES_COMMIT) in work/xetal and work/xetal-libraries, so
# the three always agree. Builds the release CLI into target/xetal,
# links bin/xetal to it and prints that path. Safe to run at any time;
# with nothing to do it only confirms the build. The clones under work/
# are pristine checkouts: never edit them.
#   scripts/toolchain.sh
# Each clone comes from the sibling checkout (../X_eTaL-ML and so on)
# when there is one, else from GitHub; XETAL_ML_SOURCE, XETAL_SOURCE
# and XETAL_LIBRARIES_SOURCE override.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"

# checkout NAME DIR COMMIT: work/DIR at COMMIT, cloned from the sibling or GitHub.
checkout() {
  local name="$1" dir="$root/work/$2" commit="$3" var="$4" src
  src="${!var:-}"
  if [ -z "$src" ]; then
    if [ -d "$root/../$name/.git" ]; then src="$(cd "$root/../$name" && pwd)"
    else src="https://github.com/softwarewrighter/$name.git"; fi
  fi
  if [ ! -d "$dir/.git" ]; then
    mkdir -p "$root/work"
    echo "toolchain: cloning $name into work/$2" >&2
    git clone --quiet "$src" "$dir"
  fi
  git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null || git -C "$dir" fetch --quiet "$src" 2>/dev/null || git -C "$dir" fetch --quiet origin
  [ "$(git -C "$dir" rev-parse HEAD)" = "$commit" ] || git -C "$dir" checkout --quiet --detach "$commit"
  [ -z "$(git -C "$dir" status --porcelain)" ] || die "work/$2 has local changes; it must be $name at ${commit:0:7}"
}

pin() { tr -d '[:space:]' < "$1"; }
checkout X_eTaL-ML xetal-ml "$(pin "$root/XETAL_ML_COMMIT")" XETAL_ML_SOURCE
checkout X_eTaL xetal "$(pin "$root/work/xetal-ml/XETAL_COMMIT")" XETAL_SOURCE
checkout X_eTaL-libraries xetal-libraries "$(pin "$root/work/xetal-ml/XETAL_LIBRARIES_COMMIT")" XETAL_LIBRARIES_SOURCE

# A stamp names the X_eTaL commit the binary was built from: the clone is
# pristine at the pin, so the same commit means nothing to rebuild.
built="$root/target/xetal/BUILT"
want="$(git -C "$root/work/xetal" rev-parse HEAD)"
if [ ! -x "$root/target/xetal/release/xetal" ] || [ "$(cat "$built" 2>/dev/null)" != "$want" ]; then
  export CARGO_TARGET_DIR="$root/target/xetal"
  out="$(cd "$root/work/xetal/components/cli" && cargo build -q --release -p xetal-cli 2>&1)" || { printf '%s\n' "$out" >&2; exit 1; }
  echo "$want" > "$built"
fi
mkdir -p "$root/bin"
# Relink only when needed, and atomically (a rename), so programs
# started together (seeds as separate processes, W10) do not race.
if [ "$(readlink "$root/bin/xetal" 2>/dev/null)" != ../target/xetal/release/xetal ]; then
  ln -sfn ../target/xetal/release/xetal "$root/bin/xetal.$$" && mv -f "$root/bin/xetal.$$" "$root/bin/xetal"
fi
echo "$root/bin/xetal"
