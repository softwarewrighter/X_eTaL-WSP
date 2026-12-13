# Tasks

Generated tasks: seeded, pure, the same on every machine. The data the
models here are trained, damaged, diagnosed, repaired and tested on,
in four disjoint splits.

```
"ta:" u_se< "Tasks"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Tasks.xtl` |
| [`docs/`](docs/README.md) | the reference: the generator, the splits, every function |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

It reads its own position-read generator (MINSTD), not Random: about
twice as fast as Random's Philox even since docs/asks.md L1 landed,
and the data the committed models were trained on stay the same.

```bash
just demo-lib Tasks     # run its demos
just run-lib Tasks      # run its test programs
just test-lib Tasks     # check every baseline
```
