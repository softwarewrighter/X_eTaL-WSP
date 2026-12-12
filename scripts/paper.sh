#!/usr/bin/env bash
# The paper, pinned at v4: arXiv 2611.34612v4 into work/paper/ (not
# committed: arXiv's license does not allow redistributing it), and its
# text, work/paper/v4.txt (pdftotext -layout, from poppler), the copy
# docs/paper.md's line references are to. Prints the text's path.
#   scripts/paper.sh
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/common.sh"
d="$root/work/paper"; pdf="$d/2611.34612v4.pdf"; txt="$d/v4.txt"
mkdir -p "$d"
[ -s "$pdf" ] || curl -sSfL -o "$pdf" https://arxiv.org/pdf/2611.34612v4
command -v pdftotext >/dev/null || die "pdftotext not found (poppler); the PDF is $pdf"
[ -s "$txt" ] || pdftotext -layout "$pdf" "$txt" 2>/dev/null
echo "$txt"
