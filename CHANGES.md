# Changes

Every commit, newest first, grouped by day in Pacific time, as
committed. Each line begins with the commit's time and a category
(`14:05` then `feat`, as below); `scripts/check-changes.sh`, in the
gate, checks the form.

Categories: `feat` new capability, `fix` a bug or wrong behavior,
`refactor` structure without behavior change, `test` tests only,
`build` build and tooling, `exp` experiments, `docs` documentation,
`design` a decision recorded, `plan` saga planning and reordering,
`chore` agentrail bookkeeping (step complete, saga archive).

## 2026-12-11

- 16:46 `build` The repository builds and checks itself (Saga 1 step 1, scaffold). One pin, XETAL_ML_COMMIT (X_eTaL-ML 532b7ef); X_eTaL (d1ba8a2) and X_eTaL-libraries (c7e812e) are the commits X_eTaL-ML pins, so the three cannot disagree. Scripts in bash only, adapted from X_eTaL-RSI and X_eTaL-fine-tuning, their Python rewritten: toolchain (clones from the sibling checkouts when present, builds once per X_eTaL commit), xt and libpath (paths relative to the caller), libraries and experiments (layout checks, reg-rs baselines, doc examples, templates), spelling, CHANGES.md's form, no Python, Ruby or JavaScript, markdown, a self-test making a library and an experiment from the templates; the gate and a justfile. An experiment's README names its reproduction class. CLAUDE.md rewritten for this repository (AGENTS.md stays its symlink); README's status and build; docs/asks.md.
- 10:37 `docs` README: introduction, summary, status, build, copyright, license; LICENSE, COPYRIGHT, CLAUDE.md and its symlink AGENTS.md committed.
- 10:21 `docs` docs/research.pdf, the research conversation behind the plan (archival, not normative).
- 10:19 `plan` docs/plan.md: Forward Weight-Space Programming (arXiv 2611.34612 v4) in X_eTaL, decisions W1 to W10, six sagas; agentrail saga 1 (repair), seven steps.
- 09:08 `chore` The repository created.
