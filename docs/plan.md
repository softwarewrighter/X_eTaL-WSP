# X_eTaL-WSP -- Implementation Plan

Forward Weight-Space Programming (FWSP) in X_eTaL: repairing and
adapting a trained network by computing its new weights directly, from
forward passes and closed-form linear algebra, with no backpropagation
and no LLM; and measuring where that stops working.

| Repo | Answers |
| ---- | ------- |
| X_eTaL | what the language is |
| X_eTaL-ML | how networks are written and trained in it |
| X_eTaL-fine-tuning | how trained weights are adapted, as lessons |
| **X_eTaL-WSP** | **whether a fixed program can diagnose, repair and verify a network's weights, and when it must decline** |

Sources: the paper (below), which governs; and `docs/research.pdf`, a
design conversation, archival and not normative (it had read v1 of the
paper only). Reimplementing reasoning-from-scratch, half of that
conversation, belongs to another repository and is out of scope here.

## The paper

Lin Yao, "Do We Really Need an LLM for Weight-Space Programming? A
Unified Forward-Only Optimization Framework and Its Capability
Boundaries", arXiv 2611.34612. **Pinned: v4 (2026-12-07).** v1 differs
in framing and content; anything taken from it is labeled v1.

The paper gives its code's address as
`github.com/synsis/weight_space_programming`; on 2026-12-11 that was
not found (404). This is therefore a clean-room implementation from
the paper's text, and nothing can be checked against reference code.

### What it claims, in four stages

| Stage | Does | Computes |
| ----- | ---- | -------- |
| 1 Probe, localize | where to edit | per matrix `rho = max\|W\| / med\|W\|`, `eta = max row norm / med row norm`; activation means, covariances, Grams |
| 2 Protected subspace (optional) | which direction is safe, when only contrastive examples exist | `max tr(U' S U)` subject to `U' A U = I`, `Qkeep' U = 0` (Eq. 1) |
| 3 Compile weights | how to change them | O1 to O4, below |
| 4 Verify (optional) | keep the edit or roll back | keep iff mean paired gain >= tau_gain, z >= z_min, retention change >= -eps |

| Operator | Closed form | For |
| -------- | ----------- | --- |
| O1 clip, rescale | `W' = clip(W, +-tau med\|W\|)`; a row over `tau_r` times the median row norm scaled down to it | bit flips, outlier rows; needs no data |
| O2 subspace | `W' = (I - alpha U U') W`, optionally `b' = (I - alpha U U') b + alpha U U' mu+`; or one row plus `gamma d'` (Protected FisherGate) | backdoors, unwanted behavior; unlabeled pairs |
| O3 moments | `W' = W G`, `b' = b + W c`, `G = diag(s_clean / (s_shift + eps))`, `c = mu_clean - G mu_shift` | a shifted input distribution; unlabeled |
| O4 ridge | `W' = W + M (G + lambda I)^-1`, `M = sum a/c R D X'`, `G = sum a/c X D X'` (Eq. 2 to 5, 10) | labeled adaptation, pruning, new classes, merging teachers |

The constants the paper states: tau in {6, 10, 14}; tau_r 2.5; lambda
proportional to `tr(K)/N`; Algorithm S2's thresholds tau_anom 4.0,
tau_Fisher 0.05, tau_shift 0.08, tau_H 0.95; gains of +1.0 points (O1)
and +0.5 (O2 to O4); z_min "0.5-1.0" and eps_ret "0.03-0.05", ranges
whose value per experiment is not given. `docs/paper.md` (Saga 1) will
hold every equation, where it is implemented, and every choice the
paper leaves open.

### What can be reproduced here, and what cannot

Every result says which of these it is, and a toy result is never
presented as the paper's:

| Class | Meaning |
| ----- | ------- |
| exact | same model, data, method, evaluation |
| numerical | the paper's mathematics, checked against a property or a theorem |
| conceptual | the same question on our own smaller model and data |
| extension | a question the paper does not ask |
| negative | tried, and did not hold |

Propositions 1 to 3 can be checked numerically. The operators,
Algorithm S2, the blind-repair benchmark's design and the capability
boundaries can be reproduced conceptually. The headline tables
(OpenWSP, WeightBench, 8B to 27B models, diffusion) cannot, in
interpreted X_eTaL (below); Saga 6 asks whether to go further.

## Decisions

**W1. X_eTaL, with shell scripts; no Python, Ruby or JavaScript** (the
user, 2026-12-11). The sibling repositories' scaffolding is partly
Python: it is ported to bash or X_eTaL here, or left out. The generated
loader trunk writes for a WASM page is the one JavaScript, unwritten by
us.

**W2. Rust only for the live pages** (Rust/Yew/WASM, on X_eTaL-ML's
`microscope` shell). Any other Rust, including a new helper in
X_eTaL-extensions, is a last resort: a measurement showing the need,
then the user's yes.

**W3. Reuse before writing.** At pinned commits: X_eTaL; X_eTaL-ML
(NN, Activations, Init, Optim, Learn, LoRA); X_eTaL-libraries (Matrix,
Statistics, Random, Check, Format, Strings). Siblings are never edited
from here: needs go in `docs/asks.md`.

**W4. The operators live in this repository's `libs/`.**
`research.pdf` would put them in X_eTaL-fine-tuning, but that
repository defines no functions of its own (its decision F3), and the
closed-form editing library it wants from X_eTaL-ML (FM9) is not
planned. So they are built here, with no experiment-specific code in
them, and offered to X_eTaL-ML as FM9 once settled.

**W5. Avoid the eigensolver.** Measured 2026-12-11 (M1 Max, X_eTaL
d1ba8a22):

| Operation | Time |
| --------- | ---- |
| matrix product | about 110 ns per multiply-add |
| `mx:s_olve`, 128 x 128, 4 right-hand sides | 0.24 s |
| `mx:o_rthonormal`, 8 vectors of 64 | 0.04 s |
| `mx:s_ingular` (Jacobi), 16 / 32 wide | 1.2 s / over 40 s |
| `mx:e_igenvalues`, 32 wide | 36 s |

Products and solves are affordable; full decompositions past width 16
are not. FWSP mostly does not need them: FisherGate is solves alone,
O4 is a solve, and the few leading directions Qkeep, excision and rank
truncation need come from subspace iteration (products and
`o_rthonormal`). The Jacobi functions check it on small cases.

**W6. Two sizes of model.** *Small*, about 2K parameters, fast enough
for the gate and the browser; and *50K*, four matrices as in the
paper's smallest model, whose forward pass on 1000 examples is 5 to 6 s.
Weights are trained once, offline, in X_eTaL, and committed as text
with the program, seed and log that made them. Large runs are offline
and recorded; the gate checks the record is present and that its
summary follows from it.

**W7. Four disjoint splits**: train, diagnostic, validation (Stage 4)
and test. No operator or router reads test; only a report does.

**W8. An edit is a value.** A model is immutable data, so a snapshot is
a name and rollback is using the old one. A *program* is an array of
operator records (operator, matrix, parameters), so any run can be
saved, replayed and compared. No transaction machinery is needed.

**W9. Count the cost.** Every probe returns its FPE (the paper's
measure: 1 per example forward, 2 per example backward). Wall time is
reported beside it and is the interpreter's, not comparable to the
paper's.

**W10. The large Intel server** runs the same programs: seeds and
conditions are separate processes. No native kernels are assumed.

## Layout

```
libs/          Tasks Model Faults Verify Edit Subspace Compile Scope
models/        NAME/: train.xtl, the weights, rec/ (the recorded run); offline
experiments/   NN-slug/: X_eTaL programs, reg/ baselines, rec/ recorded runs, README
docs/          plan.md paper.md asks.md report.md research.pdf
scripts/       bash, adapted from X_eTaL-RSI without its Python
shared/ web/   the live pages (Saga 5), built to the gh-pages branch
```

## Sagas

One agentrail saga is active at a time; finished ones are archived.
Each step: a failing test first, the gate, docs, a commit with
`.agentrail/`, `agentrail complete`. A saga's steps below are
confirmed when it starts, from what the last one found.

### Saga 1 -- repair  [DONE]

The smallest complete loop: damage a network, find the damage, repair
it (O1), verify on held-out data, and leave a healthy network alone.

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | scaffold | this repository's own CLAUDE.md, pins, scripts, justfile, gate, templates, README |
| 2 | paper | `docs/paper.md`: v4's equations, constants, gaps and our choices, mapped to code |
| 3 | model | `libs/Model`: an MLP as data, forward with every layer's input, FPE; the small model and its data (`libs/Tasks`, `models/mix2k`) |
| 4 | faults | `libs/Faults`: seeded, labeled damage, including none (done: the small model's accuracy under each in its reference) |
| 5 | o1 | `libs/Edit` (Stage 1's static scores, O1), experiment 01: find and repair; false positives (done: extreme weights, bit flips and rows found and repaired, no false positive on the undamaged model; columns and spikes ranked first but under the 4.0 threshold; 40% pruning a false trigger) |
| 6 | verify | `libs/Verify` (Stage 4), experiment 02: what the gate catches and what it costs (done: every good edit kept and every other rolled back at 512 examples; a 1-point repair lost below about 128; best-of-16 choosing passes a do-nothing edit 7 in 20 at 128; the whole loop repairs and returns the undamaged model identical) |
| 7 | model-50k | the 50K model trained and recorded; experiment 01 and 02 on it; the report (done: models/mix50k, 0.854 on test; recorded runs with the gate checking them; on it the loop repairs 8 of 13 hidden faults and returns the undamaged model identical; docs/report.md) |

Done when a hidden fault in the 50K network is found, repaired and
verified by one program that reads no label saying what was done, and
the undamaged network comes back unchanged.

### Saga 2 -- operators  [ACTIVE]

Confirmed at Saga 1's close (docs/report.md), with two changes from
what it found: a first step separating the set an operator's grid is
chosen on from the set Stage 4 gates on, since choosing and gating on
one set passed near-null edits 7 to 12 times in 20 (experiment 02,
G23) and every operator below has a grid (lambda, alpha, rank); and
experiment 03 takes the faults O1 left damaged on both models (65%
pruning, the spike, the unflagged columns) to O4.

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | select | Stage 4 with selection apart: `ve:c_hoose` on one set, the gate on another (the diagnostic split, or validation split in two); experiment 02 extended: the optimism with and without, at equal examples (done: `ve:p_ick`, `ve:p_art`; the rule is to choose on the diagnostic split and gate on all of validation, G23: false keeps of the best of 16 near-null edits at 128 examples fall from 7 and 12 in 20 to 1 and 2; splitting validation halves the gate's power and on the 50K model keeps a gain particular to validation) |
| 2 | o4 | ridge in primal and dual, equal to each other and to a joint fit; bias unpenalized; experiment 03: a pruned readout, a new class, and the faults O1 leaves (pruning, spikes, unflagged columns) on both models |
| 3 | o4-protected | soft retention and foils (Eq. 3, 4), the hard nullspace (Eq. 10), unprotected ridge as the control; experiment 04 |
| 4 | continual | recursive O4: Proposition 3 (any order, same answer) checked; against head fine-tuning and class means; experiment 05 |
| 5 | o3 | moment matching; experiment 06: shift and scale it fixes, and shifts it cannot |
| 6 | subspace | `libs/Subspace`: subspace iteration, Qkeep, FisherGate, rank-r excision, against Matrix's Jacobi on small cases |
| 7 | o2 | excision and bias alignment; experiment 07: a planted backdoor; Proposition 1's bound against measured loss as features overlap |
| 8 | merge | Eq. 5, several teachers from one base; experiment 08 |

### Saga 3 -- compiler

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | program | the operator record and its interpreter; save, replay |
| 2 | route | `libs/Compile`: Algorithm S2 as written, then each open choice swept |
| 3 | blind | experiment 09: ten regimes (clean, bit flip, outlier row, pruning, shift, backdoor, three compounds, and one of our own) by seeds, scored by repair and by route |
| 4 | baselines | random dispatch, exhaustive depth 2, each operator alone, at equal accounting |
| 5 | order | experiment 10: O1 then O3 against O3 then O1; the depth-2 fallback |
| 6 | unseen | experiment 11: faults no rule was written for: sign flips, quantization with bias drift, dense noise |

### Saga 4 -- boundaries

The part most worth having: where it fails, and whether that shows
beforehand.

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | span | Proposition 2: the exact floor measured; XOR and 3-bit parity with and without the feature; experiment 12 |
| 2 | scope | `libs/Scope`: rho_span, rho_spread, rho_ent (Eq. 8, 9); do they predict the winner on our tasks, leave-one-out; experiment 13 |
| 3 | budget | O4 against SGD and a two-point forward-only estimate (MeZO) at equal FPE; where SGD overtakes; experiment 14 |
| 4 | hybrid | FWSP then LoRA, LoRA alone, FWSP alone, with localization right and random; experiment 15 |
| 5 | noise | dense noise, where the right answer is to decline; experiment 16 |
| 6 | report | `docs/report.md`: each claim, its class, what we found |

### Saga 5 -- pages

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | shell | the site, catalog, publishing; a page running X_eTaL in the browser on the small model |
| 2 | microscope | damage a weight, see the scores, clip, verify |
| 3 | subspace-lab | overlap two features and watch excision stop being free |
| 4 | compiler-page | the router stepped through, stage by stage, including a refusal |
| 5 | boundary-page | parity, the floor, and the scope predictor |

### Saga 6 -- control

| # | Step | Delivers |
| - | ---- | -------- |
| 1 | control-plan | with the user: a toy sequence model for termination control; a CartPole policy; and whether to run a real model (0.6B parameters is over a minute per token at W5's rate, so it would need Rust, W2) |
| 2 | fishergate | Protected FisherGate on the toy: end a loop without ending useful work; against a constant bias, plain Fisher and OrthGate (v1) |
| 3 | cartpole | a 50K policy, damaged and backdoored, repaired: the paper's Table S10 on our own simulator |
| 4 | real-model | only if step 1 says so |

Out of scope unless Saga 6 changes it: OpenWSP and WeightBench,
diffusion and vision transformers, the recurrent `dt_bias` shift,
reasoning-from-scratch.

## Traps already seen

- **Pruning makes the median zero.** With over half a matrix's weights
  zero, `med|W|` is 0 and rho is infinite, so S2's anomaly score is
  undefined there. The paper skips O1 when the median is under 1e-12;
  what its router scores is unsaid. Settled in o1: rho and eta are 0
  there (G5), so a pruned layer is never flagged by them.
- **Pruning under half raises rho.** At 40% the median falls and the
  pruned layer passes 4.0 in 5 of 20 seeds (experiment 01): O1 is sent
  to a fault it cannot fix. Stage 4 must catch it (step verify).
- **Ranking is not the threshold.** Column and spike faults are ranked
  first but rarely pass 4.0 (experiment 01, G21).
- **S2's anomaly score divides by the median over matrices.** With four
  matrices, not hundreds, that median is itself noisy, and a 4.0
  threshold may not transfer.
- **A large weight may be right.** Clipping at 6 medians will touch
  heavy-tailed but healthy weights, hence the no-fault condition in
  every experiment.
- **The gate can be fooled by its own data**: choosing among candidates
  on validation inflates the gain measured there (W7). Measured in
  experiment 02: the best of 16 near-null edits shows +1.1 points at
  128 examples and passes the gate 7 times in 20 (G23). Since Saga 2
  step select a grid is chosen on the diagnostic split and gated on
  validation.
- **Algorithm S2 and the faults share a vocabulary**, as the paper says
  of its own benchmark; hence the unseen faults of Saga 3.
