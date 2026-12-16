# The summary of find-and-repair-50k.log: per fault, the lines, how
# often the layer hit is the one named, how often flagged (over 4.0),
# how many refused, and the range of the test accuracy damaged and
# after O1 at t = 6, 10, 14. Fixed columns: the fault (24), seed (6),
# hit (5), named (6), score (10), flagged (6), then accuracies (8 each).
function trim(s) { gsub(/^ +| +$/, "", s); return s }
function upd(k, i, v) { if (!((k, i) in lo) || v < lo[k, i]) lo[k, i] = v; if (!((k, i) in hi) || v > hi[k, i]) hi[k, i] = v }
function rng(k, i) { return ((k, i) in lo) ? lo[k, i] "-" hi[k, i] : "-" }
/^#/ || /^done$/ { next }
{
  f = trim(substr($0, 1, 24))
  if (!(f in n)) { order[++nf] = f }
  n[f]++
  if (substr($0, 31) ~ /^refused/) { ref[f]++; next }
  hit = " " trim(substr($0, 31, 5)) " "; nm = trim(substr($0, 36, 6))
  if (index(hit, " " nm " ") > 0) named[f]++
  if (trim(substr($0, 52, 6)) == "yes") flag[f]++
  for (i = 0; i < 4; i++) upd(f, i, trim(substr($0, 58 + 8 * i, 8)) + 0)
}
END {
  print "fault|lines|named|flagged|refused|damaged|t=6|t=10|t=14"
  for (j = 1; j <= nf; j++) {
    f = order[j]
    print f "|" n[f] "|" named[f] + 0 "|" flag[f] + 0 "|" ref[f] + 0 "|" rng(f, 0) "|" rng(f, 1) "|" rng(f, 2) "|" rng(f, 3)
  }
}
