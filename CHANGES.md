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

## 2026-12-14

- 12:05 `feat` libs/Edit and experiment 01 (Saga 1 step 5): Stage 1's static scores (rho, eta, S_anom, the located layer; 0 where a median is under 1e-12, G5) and O1 (clip at t medians, then cap the paper's rows, our columns, at t_r times the median norm). Properties tested: within bounds nothing changes, the clip is the nearest matrix in its box, the clip is idempotent exactly and the rescale to rounding, and O1 as a whole is not idempotent: a built case where the rescale lowers the median and a second pass clips again (G20). Column norms scaled per column, so a bit-10 flip (about 1e307) no longer makes S_anom NaN. Experiment 01 on the small model, six seeds covering every layer and a 20-seed detection sweep: extreme weights, bit-10 flips and row outliers named and flagged every time and repaired to within 2.5 points at t = 6; the undamaged model never flagged and left exactly unchanged at every t; columns and spikes ranked first but rarely over 4.0 (G21); 40% pruning a false trigger in 5 of 20; 65% pruning never flagged. Gaps G4 to G6 and G15 updated. scripts/run-experiment.sh now runs programs from reg/, as the tests do, so relative paths agree. Baselines blessed after reading them.

## 2026-12-13

- 08:44 `feat` libs/Faults (Saga 1 step 4): seeded, labeled faults with a strength knob: none, one extreme weight, an exponent bit flip (binary64, exact as a power of 2, refusing non-normal results: asks X1), an amplified row or column (the paper's, so our column or row), random unstructured pruning, a rank-1 spectral spike, two at once. Property tests for each (what changed, what did not, same seed same damage). Pruning past half pinned: the median magnitude is exactly 0 and rho as written is error[division-by-zero], eta stays 1.13 (G5). The small model's test accuracy under each fault in the reference; bit 10 is the catastrophic flip, bits 4 to 9 shrink a weight. Gaps G16 to G19 recorded. Baselines blessed after reading them.

## 2026-12-12

- 18:05 `docs` asks L1 landed: Random's r:s_amples at about 11 us a draw at the new pin (256,000 in 2.8 s, measured). libs/Tasks keeps its own MINSTD, now as a choice, not a workaround: it is about twice as fast still, and the committed models' data stay the same.
- 18:05 `build` Pin X_eTaL-ML d9a7829, moving X_eTaL d1ba8a2 to b43a534 (built-in bitwise operations, b_itXor and others) and X_eTaL-libraries c7e812e to 891e78b (Random's Philox on b_itXor, our ask L1: about 11 us a draw, was 0.19 ms). The gate passes with every baseline unchanged, models/mix2k's recorded accuracy included.
- 15:58 `feat` libs/Model, libs/Tasks and models/mix2k (Saga 1 step 3). Model: a ReLU network as a value in X_eTaL-ML's NN layout (the paper's transposition stated once), forward with every layer's input and its FPE, per-example loss and correctness, w_ith for edits as values, text save and load that round-trips exactly; its logits match Net's network, and Net's gradient matches finite differences of its losses. Tasks: MINSTD read by position (order-free, integer until the last division), Irwin-Hall noise, the clusters task, four disjoint splits; works around asks L1 (Random's counter API too slow). models/mix2k: 16-32-32-4, 1,732 numbers, trained offline once (600 full-batch Adam steps, 654 s, 3.7M FPE; just train-model): train 1.0, diagnostic 0.961, validation 0.947, test 0.945, against 0.756 validation for a linear model; the gate checks that the committed weights give exactly the recorded accuracy (2.7 s). Baselines blessed after reading them.

## 2026-12-11

- 16:55 `docs` docs/paper.md, the specification (Saga 1 step 2): v4 pinned, its code repository still not found (searched; none of the similarly named repositories is the paper's); the paper's column convention against X_eTaL-ML's row convention, every formula moved; Algorithm S1 and S2, Eq. 1 to 11, Propositions 1 to 3, the scope statistics; every constant with its place; 15 gaps (G1 to G15) with our choice and the step that settles it (z_min and eps_ret are ranges, eps_ret's unit is ambiguous, rho is infinite after pruning); the results we compare with and why ours are not the same experiment; what the paper says it cannot do; where each part will be implemented. scripts/paper.sh and just paper fetch the PDF and its text into work/paper/ (not committed).
- 16:46 `build` The repository builds and checks itself (Saga 1 step 1, scaffold). One pin, XETAL_ML_COMMIT (X_eTaL-ML 532b7ef); X_eTaL (d1ba8a2) and X_eTaL-libraries (c7e812e) are the commits X_eTaL-ML pins, so the three cannot disagree. Scripts in bash only, adapted from X_eTaL-RSI and X_eTaL-fine-tuning, their Python rewritten: toolchain (clones from the sibling checkouts when present, builds once per X_eTaL commit), xt and libpath (paths relative to the caller), libraries and experiments (layout checks, reg-rs baselines, doc examples, templates), spelling, CHANGES.md's form, no Python, Ruby or JavaScript, markdown, a self-test making a library and an experiment from the templates; the gate and a justfile. An experiment's README names its reproduction class. CLAUDE.md rewritten for this repository (AGENTS.md stays its symlink); README's status and build; docs/asks.md.
- 10:37 `docs` README: introduction, summary, status, build, copyright, license; LICENSE, COPYRIGHT, CLAUDE.md and its symlink AGENTS.md committed.
- 10:21 `docs` docs/research.pdf, the research conversation behind the plan (archival, not normative).
- 10:19 `plan` docs/plan.md: Forward Weight-Space Programming (arXiv 2611.34612 v4) in X_eTaL, decisions W1 to W10, six sagas; agentrail saga 1 (repair), seven steps.
- 09:08 `chore` The repository created.
