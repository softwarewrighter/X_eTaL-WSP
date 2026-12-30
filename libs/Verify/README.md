# Verify

Stage 4 of the paper: keep an edit only if, on held-out validation
data, its mean per-example gain, its z score and its retention change
all pass; otherwise return the original model unchanged.

```
"ve:" u_se< "Verify"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Verify.xtl` |
| [`docs/`](docs/README.md) | the reference: the rule, its units, every function, the edge cases |
| [`demos/`](demos/) | `gate.xtl`: a repair kept, its undoing and a do-nothing edit rolled back |
| [`tests/`](tests/) | reg-rs baselines: the decision and its edge cases (`basics`), selection apart from the gate (`select`), types, demos |

```bash
just demo-lib Verify     # run its demos
just run-lib Verify      # run its test programs
just test-lib Verify     # check every baseline
```
