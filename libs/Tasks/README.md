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

It works around docs/asks.md L1 (Random's counter API is too slow for
a quarter of a million draws) with its own position-read generator.

```bash
just demo-lib Tasks     # run its demos
just run-lib Tasks      # run its test programs
just test-lib Tasks     # check every baseline
```
