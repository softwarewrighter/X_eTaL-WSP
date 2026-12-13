# Faults

Seeded, labeled damage to a model's weights, including none: one
extreme weight, an exponent bit flip (exact, without bit operations),
an amplified row or column, unstructured pruning, a rank-1 spectral
spike, two at once. Each has a strength knob; the label is for scoring
only.

```
"fa:" u_se< "Faults"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Faults.xtl` |
| [`docs/`](docs/README.md) | the reference: every fault, bit flips, pruning past half, the small model's accuracy under each |
| [`demos/`](demos/) | `table.xtl`: the small model under every fault |
| [`tests/`](tests/) | reg-rs baselines: each fault's properties (`basics`), what Stage 1's scores do after pruning (`pruned`), types, demos |

It works around docs/asks.md X1 (no way to read a Float's bits) by
flipping exponent bits as exact powers of 2.

```bash
just demo-lib Faults     # run its demos
just run-lib Faults      # run its test programs
just test-lib Faults     # check every baseline
```
