# X_eTaL-WSP

Weight-space programming in
[X_eTaL](https://github.com/softwarewrighter/X_eTaL), the eXperimental
Extensible Typed Array Language: repairing and adapting a trained
neural network by computing its new weights directly, with no
backpropagation and no language model doing the editing.

## Introduction

Fine-tuning changes a network by many small steps downhill.
*Forward Weight-Space Programming* (FWSP) asks for less: run the
network forward on a few examples, look at its weights and what flows
between its layers, and solve for the change in one step of linear
algebra. Then check the result on examples it has not seen, and put
the old weights back if it is no better.

The method is from Lin Yao, "Do We Really Need an LLM for Weight-Space
Programming? A Unified Forward-Only Optimization Framework and Its
Capability Boundaries"
([arXiv 2611.34612](https://arxiv.org/abs/2611.34612)). This
repository is an independent implementation from the paper's text
(version 4). It is a natural subject for an array language: every step
is a product, a projection, a reduction or a solve over whole
matrices.

## Summary

The paper's four stages:

| Stage | Question | How |
| ----- | -------- | --- |
| 1. Probe | where is the problem? | statistics of the weights and activations |
| 2. Protect (optional) | which direction is safe to change? | a subspace kept away from what must not change |
| 3. Compile | what should the weights be? | one of the four operators below |
| 4. Verify (optional) | keep the edit? | gain and retention on held-out examples; else roll back |

and its four operators:

| Operator | What it does | For |
| -------- | ------------ | --- |
| O1 | clips outlying weights and scales down outlying rows | damaged weights |
| O2 | removes, or adds, a direction | backdoors, unwanted behavior |
| O3 | matches means and variances | inputs that have shifted |
| O4 | solves a ridge regression | new examples, new classes, merging models |

The goal is one program that finds an unknown fault in a network,
repairs it, verifies the repair, and leaves a healthy network alone;
and an honest map of where that fails. The networks are small (2
thousand to 50 thousand weights) and run on an ordinary CPU, so
results here test the paper's mathematics and repeat its questions at
small scale; they do not reproduce its results on large models.

The operators, the experiments and the checks are written in X_eTaL.
How this fits with the repositories it builds on:

| Repository | What |
| ---------- | ---- |
| [X_eTaL](https://github.com/softwarewrighter/X_eTaL) | the language |
| [X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries) | matrices, statistics, random numbers, tests |
| [X_eTaL-ML](https://github.com/softwarewrighter/X_eTaL-ML) | neural networks and their training |
| [X_eTaL-fine-tuning](https://github.com/softwarewrighter/X_eTaL-fine-tuning) | lessons in adapting a trained network |
| **X_eTaL-WSP** (this repository) | diagnosing, repairing and verifying a network's weights |

## Status

**Repair works end to end; the other operators are next.** One
program finds a damaged weight matrix with no data, repairs it (O1),
keeps the repair only if it gains on held-out data, and returns an
undamaged network unchanged. On the 50K model it repaired 8 of 13
hidden faults to within a point and left the rest alone. When several
candidate repairs are tried, the one to test is chosen on one set of
examples and tested on another, so that trying many does not let a
useless one through. What it found,
and what failed, is in [`docs/report.md`](docs/report.md); the
specification is [`docs/paper.md`](docs/paper.md), the plan
[`docs/plan.md`](docs/plan.md).

| In place | What |
| -------- | ---- |
| [`libs/Model`](libs/Model/README.md) | the model as a value, with every layer's input and its FPE |
| [`libs/Tasks`](libs/Tasks/README.md) | generated tasks in four disjoint splits |
| [`libs/Faults`](libs/Faults/README.md) | seeded, labeled damage |
| [`libs/Edit`](libs/Edit/README.md) | Stage 1's scores and O1 |
| [`libs/Verify`](libs/Verify/README.md) | Stage 4: keep an edit or roll back |
| [`models/mix2k`](models/mix2k/README.md), [`models/mix50k`](models/mix50k/README.md) | the small model (1,732 numbers, 94.5% on test) and the 50K one (52,938 numbers, 85.4%) |
| [experiment 01](experiments/01-find-and-repair/README.md) | find and repair, and false positives |
| [experiment 02](experiments/02-keep-or-roll-back/README.md) | keep or roll back: what the gate catches, misses and costs |

| Part | What | State |
| ---- | ---- | ----- |
| repair | find, fix and verify damaged weights (O1 and stage 4) | done |
| operators | O2, O3, O4, continual learning, merging | planned |
| compiler | choosing the operator automatically, tested blind | planned |
| boundaries | where it fails, and whether that shows beforehand | planned |
| pages | live demos in the browser | planned |
| control | stopping a runaway loop in a small sequence model | planned |

## Build

Requirements: git, [Rust](https://rustup.rs/),
[`just`](https://github.com/casey/just), and for the tests
[`reg-rs`](https://github.com/softwarewrighter/reg-rs) and
`sw-markdown-checker`. Everything else is fetched at a pinned commit:
X_eTaL-ML at the commit in `XETAL_ML_COMMIT`, and the X_eTaL and
X_eTaL-libraries commits it pins, into `work/` (from the sibling
checkouts next to this one when there are any, else from GitHub).

```bash
just                      # list the recipes
just xetal                # fetch the pinned repositories and build xetal (bin/xetal)
just eval "'+ r_/ 1 2 3"  # 6: an expression, every library on the search path
just gate                 # every check
```

The scripts are bash and work on macOS and Linux.

## Links

- Blog: [Software Wrighter Lab](https://software-wrighter-lab.github.io/)
- Discord: [Join the community](https://discord.com/invite/Ctzk5uHggZ)
- YouTube: [Software Wrighter](https://www.youtube.com/@SoftwareWrighter)

## Copyright

Copyright (c) 2026 Michael A Wright

## License

MIT. See [`LICENSE`](LICENSE) and [`COPYRIGHT`](COPYRIGHT).
