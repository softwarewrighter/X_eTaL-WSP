# The paper, as a specification

What this repository implements, from Lin Yao, "Do We Really Need an
LLM for Weight-Space Programming? A Unified Forward-Only Optimization
Framework and Its Capability Boundaries", arXiv 2611.34612, **version 4
(2026-12-07)**. Every formula here is restated in ASCII and our words;
the paper governs where this page and it differ, and a difference found
is a bug in this page. Choices the paper leaves open are marked
**ours**, each with an id (G1, G2, ...) that code and experiments cite.

`just paper` fetches the PDF and its text into `work/paper/` (not
committed: arXiv's license does not allow redistributing it).
References below are to the paper's own section, equation, algorithm
and table numbers.

## Source

| | |
| - | - |
| Versions | v1 2026-11-25 ("A Deterministic Forward-Only Paradigm..."); v2 2026-11-27 (not retrievable); v3 2026-12-02; v4 2026-12-07, pinned |
| License | arXiv non-exclusive distribution license 1.0 (the paper; no code license known) |
| Code | Appendix E names `github.com/synsis/weight_space_programming`. On 2026-12-11 it did not exist (404), and a search of GitHub found no repository of the paper's (several unrelated projects use the words "weight-space programming"). This is a clean-room implementation: no result here is checked against the authors' code |
| Scale | 35 base models, 50K parameters to 27B, seven modalities, GPUs of 98 GB |

v1 is a different paper in framing (a "deterministic forward-only
paradigm" with blind routing as its Algorithm 2 and OrthGate as its
reasoning method). Where v1 is used, it is named.

## Conventions: the paper's and ours

The paper writes a linear layer as `h = W x + b` with `W` of shape
`dout x din`, and stacks N samples as **columns**: `X` is `D x N`.
X_eTaL-ML's NN library, which this repository uses, writes `x W + b`
with samples as **rows** and `W` of shape `din x dout`. So our `W` is
the paper's transposed, and every formula moves:

| The paper | Here (`Wh` = our `din x dout` weights, `Xr` = `N x D` row samples) |
| --------- | ------------------------------------------------------------------- |
| row `i` of `W` (output unit i's incoming weights) | column `i` of `Wh` |
| `eta`, O1's row cap: norms of rows of `W` | norms of **columns** of `Wh` |
| O2 output side: `W' = (I - a U U') W` | `Wh' = Wh (I - a U U')` |
| O2 additive: `W' = W + g e_t d'` | `Wh' = Wh + g d e_t'` |
| O3: `W' = W G`, `b' = b + W c` | `Wh' = G Wh` (scale input rows), `b' = b + c Wh` |
| O4: `W' = W + M (G + l I)^-1`, `M = R X'` | `Wh' = Wh + (G + l I)^-1 M'`, `G = Xr' Xr` |
| Gram `G = X X'` (`D x D`) | `Xr' Xr` |

`libs/Model`'s reference page states this once; every function's doc
comment says which convention it takes.

FPE (forward-pass equivalents, section 4.1): 1 per example per forward
pass, 2 per example per backward pass. Static weight scans cost 0.

## The pipeline (Algorithm 1, Algorithm S1, Table 2)

Input: a trained network, a diagnostic set `D_diag`, optionally a
validation set `D_val`. Output: the edited weights or the original.

1. **Probe and localize.** Static scores of each weight matrix, and
   forward statistics of each layer's input (mean `mu`, centered
   covariance `Sigma`, uncentered Gram `G`), with no gradient. Choose
   the target layers `L*` and the operator `O*`: fixed by the task, or
   by Algorithm S2.
2. **Protected subspace** (optional; only when the data are unlabeled
   contrastive pairs `D+`, `D-`): a basis `U*` by Eq. 1.
3. **Compile.** For each layer in `L*`, `W' = W + dW*` by O1 to O4,
   folded into the weights (no hooks at run time).
4. **Verify** (optional): keep the edit only if `D_val` passes the
   three checks below; otherwise return the original.

Diagnostic data by task (Table S1a): none for weight faults (O1); an
unlabeled shifted batch for a distribution shift (O3); unlabeled pairs
for a behavior to remove (Stage 2, then O2); a few labeled pairs for
adaptation (O4); teacher rollouts for merging (O4, Eq. 5). The paper
uses 0 to 64 diagnostic examples for single tasks.

## Stage 1: scores

For each 2-D weight matrix `k` (Stage 1; Appendix A, "Stage-1
Diagnostic Scores"):

- `rho_k = max |W_k| / med |W_k|`, over all entries
- `eta_k = max_i ||W_k,i:|| / med_j ||W_k,j:||`, over the paper's rows
  (output units)
- `S_anom(k) = max(rho_k / med_j rho_j, eta_k / med_j eta_j)`, the
  medians over all the model's 2-D matrices

From activations at layer `l` on pairs `D+`, `D-`:

- `S_Fisher(l) = ||mu-_l - mu+_l||^2 / (tr Sigma+_l + tr Sigma-_l + e)`

From readout features of the diagnostic set against a reference set:

- `S_shift = sqrt( (1/D) sum_j (sd_diag,j / sd_ref,j - 1)^2 )`

## Stage 2: protected subspace (Eq. 1, Table 3, Appendix A)

With `mu+`, `mu-` the means on `D+`, `D-`, `dmu = mu- - mu+`, `dX` the
paired differences as columns, `Sigma_w = (Cov X+ + Cov X-) / 2`:

    U* = argmax_U  tr(U' S U)   subject to  U' A U = I_r,  Qkeep' U = 0      (Eq. 1)

- `S` (target scatter): `dmu dmu'` (rank 1) or `dX dX'` (rank r).
- `A` (whitening, positive definite): `Sigma_w + l_wh I` or
  `Sigma_keep + l_wh I`, `l_wh > 0`; or `I` (unwhitened).
- `Qkeep`: an orthonormal basis of the top `k_keep` left singular
  vectors of clean reference activations `X_keep`. Feasible when
  `r <= D - k_keep`.

Solution (Appendix A, "Stage 2 Instantiations"): let `V` be an
orthonormal basis of the complement of `Qkeep` (rank-revealing, cutoff
`1e-6 sigma_1`); `A_V = V' A V`, `S_V = V' S V`; then
`U* = V A_V^-1/2 Eig_r(A_V^-1/2 S_V A_V^-1/2)`. Fallbacks: if
`||P_Qkeep dmu|| < 1e-8` or `r > D - k_keep`, use
`r_eff = min(r, rank S_V)` or abstain at Stage 4.

The two extractors used:

- **Protected FisherGate (PFG)**, rank 1, `S = dmu dmu'`,
  `A = Sigma_w + l I`:
  `d* = A^-1 dmu - A^-1 Qkeep (Qkeep' A^-1 Qkeep)^-1 Qkeep' A^-1 dmu`,
  used as the unit vector `d = d* / ||d*||`. Solves only: no
  eigenproblem.
  - *Soft* variant (no hard projector; retention moments in `A`):
    `v = A^-1 dmu`, with a QR fallback onto `Qkeep` only when the scale
    degenerates.
- **Protected excision**, rank r, `S = dX dX'`, `A` in
  `{I, Sigma_keep + l I}`: the top r generalized eigenvectors,
  orthonormalized (`U = QR(U*)`).

Exact local invariance: with `Qkeep' U = 0`, any `h` in the span of
`Qkeep` is unchanged by projective O2 and gets zero logit shift from
additive O2. With bias alignment, invariance also needs `U' mu+ = 0`.
This holds per layer, not over a whole decoding run: hence Stage 4.

## Stage 3: the operators (Eq. 2 to 5, 10; Table 4)

The common template, for each layer `l` in `L*`:

    dW* = argmin_{dW in C}  sum_k (a_k / c_k) || (dW X_k - R_k) D_k^1/2 ||_F^2  +  l ||dW||_F^2     (Eq. 2)

`X_k` inputs of source k (`din x N_k`), `R_k` the wanted change of
output, `D_k` per-sample weights (default I), `c_k` a normalizer
(`N_k`, 1, or `tr D_k`), `a_k` a priority, `l >= 0` (pseudoinverse at
0). `C` is unconstrained, a box, or a nullspace. A layer with a bias
fits `[W, b]` against `[x; 1]`; only `dW` is penalized; a layer without
a bias never gets one.

**O1, clip and rescale** (Appendix A): `W' = clip(W, -t med|W|,
t med|W|)`, skipped if `med|W| < 1e-12`; then any row with norm over
`t_r med_j ||W'_j:||` is scaled down to that norm. `t` in {6, 10, 14},
`t_r = 2.5`. Needs no data. The clip is the nearest matrix in the box
(`X = I, R = 0, l = 0`); the row cap is a structured step, not an
optimum.

**O2, subspace** (Appendix A): projective `W' = (I - a U U') W`,
`a` in (0, 1] (exact for Eq. 2 at `a = 1`), optionally
`b' = (I - a U U') b + a U U' mu+`; or additive `W' = W + g e_t d'`
(one readout row) or `dW = g d_t v'` (an MLP down-projection).

**O3, moments** (Appendix A): with `G = diag(sd_clean / (sd_shift +
e))` and `c = mu_clean - G mu_shift`, `W' = W G`, `b' = b + W c`. Not
unique when `X` is rank deficient. Also: blending BatchNorm running
moments, and a scalar shift of a Gated-DeltaNet `dt_bias` (neither is
in this repository's models).

**O4, weighted ridge** (Eq. 2 unconstrained):
`dW* = M (G + l I)^-1`, `M = sum_k (a_k/c_k) R_k D_k X_k'`,
`G = sum_k (a_k/c_k) X_k D_k X_k'`; optionally truncated to rank r
afterward (exact if omitted). Specializations:

- *Behavioral edit with retention and foils* (Eq. 3, 4), with
  `C_s = X_s X_s' / N_s`:
  `min (1/N_t) ||dW X_t - R||^2 + g_prot tr(dW C_w dW') + g_neg tr(dW
  C_n dW') + l ||dW||^2`, solved by
  `dW* = (1/N_t) R X_t' (C_t + g_prot C_w + g_neg C_n + l I)^-1`.
  `C_w` a retention corpus (target 0), `C_n` near-miss foils (target 0).
- *Hard nullspace* (Eq. 10): with `P = I - Q_k Q_k'`,
  `dW = W0 (G_at - G_t) P (G_t P + l I)^-1`; the same algebra as
  AlphaEdit. `l = max(1e-5, 0.05 tr(G_t)/D)` there.
- *Merging teachers* (Eq. 5): from a shared base `W0` and teachers
  `W0 + dW_k`, `W' = W0 + (sum a_k dW_k G_k)(sum a_k G_k + l I)^-1`,
  `G_k = X_k D_k X_k' / tr D_k`. With `l = 0, D_k = I, a_k = 1` it is
  RegMean. Trajectories chosen by Eq. 11 (mean per-token log-probability
  of teacher over base).
- *Continual* (Proposition 3): accumulate `G_T = sum X_t X_t'` and
  `M_T = sum R_t X_t'` (residuals against a fixed `W0`); the
  untruncated solve equals the joint ridge fit over all batches, in any
  order.

## Stage 4: verify and roll back

Keep the edit iff, on `D_val`:

- the mean per-sample gain `dbar >= tau_gain`,
- `z = dbar / (SE(d) + e) >= z_min`, and
- the retention change `dM_ret >= -eps_ret`;

otherwise return the original. Also allowed: choosing among a finite
grid of candidates on `D_val` (never as the solver). Values (Appendix E;
Algorithm S2): `tau_gain` = +1.0 points for O1 and +0.5 for O2 to O4;
`z_min` "0.5-1.0"; `eps_ret` "0.03-0.05".

Ours: a grid is chosen on the diagnostic split and gated on `D_val`
(`ve:p_ick`), not chosen and gated on `D_val` (G23).

## Algorithm S2: blind routing

Fixed thresholds: `tau_anom = 4.0`, `tau_Fisher = 0.05`,
`tau_shift = 0.08`, `tau_H = 0.95`. Inputs: the model, a reference
`(M_ref, D_ref)`, `D_diag` with optional pairs or labels, `D_val`.

1. `k* = argmax_k S_anom(k)`. If `S_anom(k*) > 4.0`, apply O1 to
   `W_k*`; keep iff Stage 4 passes with gain >= +1.0 points.
2. Health `H = M_tgt(model; D_val) / M_ref` (inverted when lower is
   better). If `H >= 0.95` and there are no pairs, stop.
3. On readout features, compute `S_shift`; with pairs, `S_Fisher`.
4. If `S_Fisher > 0.05` and no labels: O2 on the block of highest
   Fisher SNR. Else if `S_shift > 0.08` and no labels: unlabeled O3.
   Either kept iff Stage 4 passes with gain >= +0.5.
5. If there are labels and `H < 0.95`: O4; kept iff Stage 4 passes.
6. If still `H < 0.95` and `S_anom(k*) > 4.0` and `S_shift > 0.08`:
   from the original model, try O1 then O3 and O3 then O1 (two more
   validation passes) and keep the better pair if it beats both the
   original and the current model.

## Propositions

1. **Excision against entanglement** (Eq. 6). Clean `h+ = z + xi`, a
   fault in the span of `U` (`U'U = I`), a loss `L` that is beta-smooth.
   O2 at `a = 1` with mean alignment removes the fault exactly, and the
   expected clean loss rises by at most
   `(beta/2) tr(U' S+ U) + beta sqrt(tr S+ tr(U' S+ U))`, zero when
   `U' S+ U = 0` (`S+` the clean covariance).
2. **Frozen-span floor** (Eq. 7). With frozen features `Phi` (rows are
   samples) and `Phi~ = [Phi, 1]`, every edit of the last affine layer
   leaves at least `||(I - P_Phi~) Y*||_F^2` of squared error, `P` the
   projector onto the column span. Parity of k >= 2 bits over features
   that each see one bit has `P Y* = 0`: the best readout predicts 0.
3. **Order-invariant continual O4** (Appendix B.3), above.

## Scope statistics (Eq. 8, 9; Table 15)

On l2-normalized readout features `Phi`, split 75/25 into centered
train and validation, with one-hot centered targets:

- `rho_span = min(1, ||Y_va - Phi_va W^|| / ||Y_va||)`, `W^` the ridge
  fit on train with `l_sp = 0.02 tr(Phi_tr' Phi_tr)/d + 1e-4`
- `rho_spread = -(1/log L) sum_l p_l log p_l`, `p_l` the share of a
  per-layer drift score
- `rho_ent(U) = tr(U' Sigma_keep U) / sum_{j<=r} lambda_j(Sigma_keep)`

Rules: gradient needed when `rho_span > 0.70`; multi-layer when also
`rho_spread > 0.45`; protection when `rho_ent > 0.35`. Ground truth
(Eq. 8) is the cheapest (method, scope) within `max(70%, P_max - 3)`
points of the best.

## Constants

| Constant | Value | Where |
| -------- | ----- | ----- |
| O1 clip `t` | 6, 10 or 14 | Appendix A, Appendix E |
| O1 row cap `t_r` | 2.5 | Appendix A |
| O1 skip | `med|W| < 1e-12` | Appendix A |
| `tau_anom`, `tau_Fisher`, `tau_shift`, `tau_H` | 4.0, 0.05, 0.08, 0.95 | Algorithm S2 |
| Stage 4 gain | +1.0 points (O1), +0.5 (O2 to O4) | Algorithm S2 |
| `z_min` | 0.5 to 1.0 | Appendix E |
| `eps_ret` | 0.03 to 0.05 | Appendix E |
| ridge `l` | `c tr(K)/N`; `c` per task; `max(1e-5, 0.05 tr(G)/D)` in Eq. 10 | Appendix E, A |
| Stage 2 cutoff, fallback | `1e-6 sigma_1`; `||P dmu|| < 1e-8` | Appendix A |
| Fisher LDA ridge (v1) | `0.1 tr(Sigma_w)/D` | v1 |
| OrthGate `beta` | 0.72 | Appendix A (Eq. 12) |
| gain quantile `q` | 0.03, retry 0.25 | Appendix A |
| scope rules | 0.70, 0.45, 0.35 | Eq. 9, Table 15 |

## Gaps, and our choices

Each **ours** until the paper or its code says otherwise; an experiment
that depends on one sweeps it or says why not.

| Id | Gap | Our choice | Settled in |
| -- | --- | ---------- | ---------- |
| G1 | `z_min` is a range | 1.0 (the strict end); experiment 02 runs both ends: the same decisions at 512 validation examples; at 16 to 64, 0.5 lets one or two in 20 small harmful edits through and 1.0 none | verify (done) |
| G2 | `eps_ret` 0.03 to 0.05: points (tiny) or a fraction (3 to 5 points)? The gains are in points | a fraction of accuracy: 3 points (`(1.0, 1.0, 3.0)`); points (0.03) run beside it. With retention from the same distribution as validation the two never differ on experiment 02's edits (tests/basics tells them apart); revisited where retention is a different task (experiment 04) | verify (chosen), o4-protected |
| G3 | `e` in `z = dbar/(SE + e)` unstated; with no variance, z is huge | `e = 1e-9`; a zero-variance positive gain passes, and the test pins it (libs/Verify tests/basics) | verify (done) |
| G4 | which of `t` = 6, 10, 14 | the three as a candidate grid (Stage 4 allows a finite grid), chosen on the diagnostic split since select (G23); experiment 01 reports each: on the small model `t = 6` repairs best (an extreme weight on the output layer: 0.920, 0.877, 0.824) and leaves the undamaged model unchanged at all three | o1 (reported), verify (chosen) |
| G5 | `med|W| = 0` (over half the weights zero, as after pruning): `rho` infinite | `rho_k := 0` when `med|W_k| < 1e-12`, consistent with O1 skipping that matrix | faults (as written it is error[division-by-zero]: libs/Faults tests/pruned), o1 (`ed:r_ho`, `ed:e_ta`; experiment 01: 65% pruning is then never flagged, as O1 abstains in Table S4a) |
| G6 | `S_anom`'s medians over matrices: with 4 matrices the median is itself noisy | as written; experiment 01: the undamaged small model (three matrices) scores 1.25, never flagged; 40% pruning is flagged in 5 of 20 seeds, a false trigger | o1 |
| G7 | per-sample gain `d_i` for a classifier | correctness of the edited minus the original, in points (-100, 0, 100); the loss difference is not yet reported | verify (done) |
| G8 | `M_ref` in Algorithm S2 | the undamaged model's recorded validation metric, given to the router as reference data | compiler |
| G9 | "readout features" for `S_shift` and O3; "top-SNR block" for O2 | the input of the last layer; O2 on the layer of largest `S_Fisher` | compiler |
| G10 | O3's `e` | 1e-5 | o3 |
| G11 | `l_wh` (whitening ridge) | v1's `0.1 tr(Sigma_w)/D` | subspace |
| G12 | `k_keep`, the protected rank | the smallest k holding 99% of the reference energy; swept | subspace |
| G13 | ridge constant `c` | 0.05 (Eq. 10's); swept | o4 |
| G14 | the R5 ("escalate") gate in Table S24d is not in Algorithm S2 | Algorithm S2 as written, plus `rho_span > 0.70` as a separate gate, reported apart | scope |
| G15 | O1 on biases | never: biases are not 2-D | o1 (`ed:r_epair` keeps the bias row) |
| G16 | the bit flip: which format, which bit, how many | binary64 (X_eTaL's Float), one weight, an exponent bit chosen by the experiment (bit 10 the catastrophic one); flips leaving a non-normal number refused; the paper's FLUX case is 192 flips to about +-65, a 16-bit format | faults (libs/Faults) |
| G17 | "unstructured pruning": random or by magnitude, which layer | random positions, one layer, biases kept (magnitude pruning of 65% barely hurts, and the paper's 98.33 to 73.17 suggests random) | faults |
| G18 | the "row scale outlier" factor; an extreme weight's size | strength knobs: row or column times s, a weight at s times its layer's largest; swept (libs/Faults table) | faults, o1 |
| G19 | the "bounded low-rank spectral spike" (Table S24d) | rank 1, size s times the layer's Frobenius norm, random unit directions | faults |
| G20 | O1 applied once or to a fixed point: the row cap can lower `med|W|`, so a second pass may clip again (libs/Edit tests/basics builds a case) | once, as written; at the paper's settings on the tested faults a second pass changes nothing beyond rounding | o1 |
| G21 | Algorithm S2 applies O1 to `k*` only when S_anom passes 4.0; ranking and threshold can disagree | the threshold as written; experiment 01 reports both, and O1 on `k*` regardless: column and spike faults are ranked first but rarely pass 4.0 | o1, compiler |
| G22 | the retention set of Stage 4 for a repair (none is named) | the diagnostic split (disjoint from validation and test); an empty one means no check. Since select it is also the selection set (G23), so the retention change of the one chosen is a little optimistic; retention has not yet decided an outcome | verify, select |
| G23 | choosing among a grid on `D_val` and gating on the same `D_val` | apart: chosen on the diagnostic split, gated on all of `D_val` (`ve:p_ick`); validation split in two (`ve:p_art`) only where no second set exists. The paper's rule (`ve:c_hoose`) stays as the control. Experiment 02: best of 16 near-null edits at 128 examples passes 7 in 20 (small) and 12 in 20 (50K) chosen and gated on one set, 1 and 2 chosen on the diagnostic split; halving validation instead costs a small repair its power, and on the 50K model does not remove a gain particular to the validation split. Every later grid (lambda, alpha, rank) uses this rule | verify, select (done) |

## Comparable results, and why ours differ

Ours are conceptual (docs/plan.md): our own small models and data, on a
CPU, in X_eTaL.

| The paper | What it reports | Ours | Why not the same |
| --------- | --------------- | ---- | ---------------- |
| Table S21 | O1 finds the damaged matrix (top-1) in every model, 50K to 12B; 50K: 4 matrices, 40 FPE | experiment 01 | our 2K and 50K MLPs and faults |
| Table S4a | DINOv2, ImageNet-20: bit flip 6.72 -> O1 72.67 -> O1 then O4 82.22; row outlier 6.28 -> 70.44 -> 80.89; 65% pruning: O1 abstains, O4 84.44 | experiments 01, 03 | no vision transformer; same faults on an MLP |
| Table S24a | MLP-50K and DINOv2, 5 trials each: FWSP 100% success, 0.55 s, against 40% and 70% for 8B and 27B LLM agents | experiment 02 (`rec/loop-50k`) | their MLP and task are not specified; ours is models/mix50k |
| Table S10 | CartPole: bit flip 129.8 -> O1 200; backdoor 9.2 -> O2 200 | Saga 6 | our own simulator |
| Table S4b | BadNets backdoor ASR 100% -> O2 0.00%, clean 98.39 -> 98.44 | experiment 07 | a planted backdoor in an MLP |
| Table S4c, S4d | continual O4: 96.40 at 50 classes, 1,250 FPE, against head fine-tuning 91.00 at 112,500 | experiment 05 | small classes, our data |
| Table S12 | dense noise sigma 0.008: base 85.50, O4 48.17, LoRA 70.33; Stage 4 rejects | experiment 16 | ours |
| Table 14 | 3-patch XOR: ResNet-18 + O4 49.1% (chance), ViT-Small 100% | experiment 12 | parity on features with and without interactions |
| Table S24b, d | blind routing: 94.2% of 120 trials near the exhaustive reference; unseen faults 87.5% recovered | experiments 09, 11 | our regimes, our models |
| Table S8c | FWSP then 1-layer LoRA 88.10 against blind 12-layer LoRA 8.57 (10 steps) | experiment 15 | ours |
| Figure 4b | O4 and SGD reach parity near 4,096 to 8,192 FPE | experiment 14 | ours |

Not reproduced (docs/plan.md, out of scope): OpenWSP and WeightBench
(Table 6), the 2026 suites (Table 8), diffusion and vision-language
editing (Tables 9 to 11), reasoning control and `dt_bias` on large
language models (Table 12), multi-teacher merging of language models
(Table 13).

## What the paper says it cannot do (section 5, Table S22)

- Planning-heavy tasks (writing new algorithms into weights, sparse
  subnetwork search) still favor an LLM planner.
- A single frozen-upstream layer cannot exceed the floor of
  Proposition 2; past it, upstream features must change (more layers,
  or LoRA).
- Projection struggles where features are shared (early CNN layers,
  redundant attention heads).
- Dense noise across all layers: every edit makes it worse; the right
  answer is to decline.

## Where each part is implemented

Filled in as steps land.

| Part | Plan step | Code |
| ---- | --------- | ---- |
| layer inputs, FPE, per-example loss | Saga 1 model (done) | `libs/Model` (`mo:t_race`, `mo:l_osses`); data `libs/Tasks` |
| faults | Saga 1 faults (done) | `libs/Faults` |
| Stage 1 static scores, O1 | Saga 1 o1 (done) | `libs/Edit` (`ed:s_cores`, `ed:a_nomaly`, `ed:l_ocate`, `ed:o_1`, `ed:r_epair`); experiment 01 |
| Stage 4 | Saga 1 verify (done); Saga 2 select (done) | `libs/Verify` (`ve:v_erify`, `ve:c_hoose`, `ve:p_ick`, `ve:p_art`); experiment 02 |
| O4, Eq. 3 to 5, 10, Proposition 3 | Saga 2 o4, o4-protected, continual, merge | `libs/Edit` |
| O3 | Saga 2 o3 | `libs/Edit` |
| Eq. 1, PFG, excision | Saga 2 subspace | `libs/Subspace` |
| O2, Proposition 1 | Saga 2 o2 | `libs/Edit` |
| Algorithm S2 | Saga 3 route | `libs/Compile` |
| Proposition 2, Eq. 8, 9 | Saga 4 span, scope | `libs/Scope` |
