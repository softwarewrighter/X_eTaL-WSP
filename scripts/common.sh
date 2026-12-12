# Shared by the scripts (source it): the repository root, as the
# calling script sees it (logical, so a directory of symlinks, as
# scripts/selftest.sh makes, is a root of its own), and small helpers.
# Bash 3.2 compatible (macOS).
root="$(cd "$(dirname "${BASH_SOURCE[1]}")/.." && pwd)"

die() { echo "$(basename "$0"): $*" >&2; exit 1; }

# relpath TARGET BASE: TARGET relative to BASE, both absolute, logical.
relpath() {
  local t="${1%/}" b="${2%/}" up=""
  while [ "$t" != "$b" ] && [ "${t#"$b"/}" = "$t" ]; do
    b="${b%/*}"; b="${b:-/}"; up="../$up"
    [ "$b" = / ] && { echo "${up}${t#/}"; return; }
  done
  if [ "$t" = "$b" ]; then up="${up%/}"; echo "${up:-.}"; else echo "${up}${t#"$b"/}"; fi
}
