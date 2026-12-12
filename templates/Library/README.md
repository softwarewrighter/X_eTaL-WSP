# __NAME__

__SUMMARY__

```
"__ALIAS__" u_se< "__NAME__"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `__NAME__.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, where it comes from |
| [`demos/`](demos/) | programs that use it |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the exports' types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo-lib __NAME__     # run its demos
just run-lib __NAME__      # run its test programs
just test-lib __NAME__     # check every baseline
```
