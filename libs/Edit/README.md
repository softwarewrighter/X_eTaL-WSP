# Edit

Stage 1's static scores (rho, eta, the anomaly score over matrices)
and the closed-form weight operators, starting with O1: clip at `t`
medians, then cap the paper's rows at `t_r` times the median norm.
They read no data.

```
"ed:" u_se< "Edit"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Edit.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, the scores, O1 and its properties |
| [`demos/`](demos/) | `repair.xtl`: find and repair one extreme weight in the small model |
| [`tests/`](tests/) | reg-rs baselines: scores and O1's properties (`basics`), types, demos |

```bash
just demo-lib Edit     # run its demos
just run-lib Edit      # run its test programs
just test-lib Edit     # check every baseline
```
