# The summary of loop-50k.log: how many faults the program edited and
# how many it returned unchanged, by what it did, and whether the
# undamaged model came back identical (the log's last value, 1).
/^#/ { next }
/^1$/ { same = 1; next }
/^0$/ { same = 0; next }
{
  w = substr($0, 35, 28); gsub(/^ +| +$/, "", w); sub(/^layer [0-9]+, t [0-9]+, /, "", w)
  k = $NF " (" w ")"; if (!(k in c)) order[++nk] = k; c[k]++; n++
}
END {
  print "faults: " n
  for (j = 1; j <= nk; j++) print order[j] ": " c[order[j]]
  print "undamaged model identical: " (same ? "yes" : "no")
}
