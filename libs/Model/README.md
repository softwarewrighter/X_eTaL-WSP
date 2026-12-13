# Model

A ReLU network as a value: forward with every layer's input, the FPE it
cost, loss, accuracy, text save and load. What every stage reads
(layer inputs for Stage 1, O3 and O4; per-example losses for Stage 4)
and what every operator edits.

```
"mo:" u_se< "Model"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Model.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, the paper's layout against ours, examples |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`mix2k` checks the committed model, [models/mix2k](../../models/mix2k/README.md)), the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib Model     # run its demos
just run-lib Model      # run its test programs
just test-lib Model     # check every baseline
```
