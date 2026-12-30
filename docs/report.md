# Report

What this repository has found, claim by claim, with each result's
class (docs/plan.md: exact, numerical, conceptual, extension,
negative) and the paper's numbers beside ours where they are
comparable in kind. The paper is Lin Yao, arXiv 2611.34612, v4. Our
models are small MLPs on generated tasks, trained and run in
interpreted X_eTaL. **No result here is the paper's result**; a
conceptual result asks the same question of a smaller system.

## Saga 1: repair

The smallest complete loop: damage a network, find the damage with no
data, repair it with O1, verify on held-out data, and leave a healthy
network alone.

### The models

| Model | Shape | Numbers | Task | Test accuracy | Linear baseline (validation) |
| ----- | ----- | ------- | ---- | ------------- | ---------------------------- |
| [mix2k](../models/mix2k/README.md) | 16-32-32-4 | 1,732 | 16 inputs, 4 classes, 16 clusters | 0.945 | 0.756 |
| [mix50k](../models/mix50k/README.md) | 32-160-160-128-10 | 52,938 | 32 inputs, 10 classes, 40 clusters | 0.854 | 0.529 |

The paper's smallest model is an MLP of 50K parameters with four
matrices (Tables S21, S24a); its task and layout are not given. Ours
matches the count of parameters and matrices, nothing else. Each model
was trained once, offline (11 and 95 minutes on an M1 Max), with its
program, seed and log committed.

### Results

| Claim | The paper | Ours | Class |
| ----- | --------- | ---- | ----- |
| Stage 1's static scores find the damaged matrix (top-1) | Table S21: every model from 50K to 12B; 50K: 4 matrices, 40 FPE | extreme weights, bit-10 flips, row and column outliers: named 6 of 6 (2K) and 8 of 8 (50K), 0 FPE; experiment 01 | conceptual |
| O1 repairs a bit flip and a row outlier with no data | Table S4a, DINOv2: bit flip 6.72 to 72.67; row outlier 6.28 to 70.44 | bit-10 flips 0.309 to 0.855 damaged, 0.853 to 0.857 after (50K, t = 6; undamaged 0.854); rows 0.653 to 0.840, 0.715 to 0.854 | conceptual |
| O1 abstains on 65% pruning | Table S4a: O1 abstains, O4 84.44 | never flagged on either model, and O1 skips the matrix (median 0, G5) | conceptual |
| One program repairs a hidden fault (MLP-50K, 5 trials) | Table S24a: 100% success, 0.55 s | detect, O1 at t 6/10/14 chosen on the diagnostic split, Stage 4 on validation: 8 of 13 damaged 50K models repaired to within 1 point (the other 5 not flagged, or rolled back), the undamaged one returned identical; experiment 02 | conceptual |
| O1 leaves a healthy model alone | the paper names the risk of heavy-tailed healthy weights | no weight changed at t 6, 10 or 14 on either model; the largest weight is 4.2 (2K) and 4.0 (50K) medians | conceptual |
| Stage 4 returns the original when an edit does not help | Stage 4, Algorithm S2; Table S12 | at 512 validation examples every harmful or do-nothing edit is rolled back on both models | conceptual |
| O1 is a projection onto a box | Table 4, Appendix A | the clip is the nearest matrix in the box and idempotent; O1 as a whole is not idempotent (libs/Edit) | numerical |

### What failed, or was not in the paper

- **The threshold, not the ranking, is what misses.** Spikes and (on
  the small model) column faults are ranked first by S_anom but rarely
  pass 4.0, so Algorithm S2 leaves them. On the 50K model spikes are
  flagged 3 of 8 at strength 3, and O1 barely helps them when it acts
  (G21). Negative.
- **40% pruning is a false trigger on the small model:** the median
  falls, rho rises, and 2 of 6 seeds pass 4.0 (5 of 20 in the sweep).
  Stage 4 catches it. On the 50K model it never triggers. Conceptual.
- **rho as written divides by zero** after pruning past half; we score
  it 0 (G5). Negative, for the formula as written.
- **The gate on small sets:** a 1-point repair is a coin toss at 128
  validation examples. On the 50K model harmful edits pass even at
  z_min 1.0, 1 or 2 times in 20, on 32 to 256 examples. Extension.
- **Choosing and gating on one set** (which the paper allows) passes
  near-null edits: 7 in 20 at 128 examples on the small model, 12 in
  20 on the 50K one, with 2 and 3 of those losing on test (G23).
  Extension.
- **Retention never decided anything**, because our retention set (the
  diagnostic split) comes from the validation set's distribution. The
  two readings of eps_ret (G2) are not yet told apart on a real edit.

### Cost

Stage 1 and O1 cost 0 FPE. Stage 4 costs 2 FPE per validation and
retention example (1,536 here), and choosing among three values of `t`
adds 2,048. In wall time the 50K loop takes about 40 s a model,
interpreted. That is not comparable to the paper's 0.55 s.

## Saga 2: operators (in progress)

| Claim | The paper | Ours | Class |
| ----- | --------- | ---- | ----- |
| A grid may be chosen on `D_val` and gated on it | Stage 4 allows a finite grid on `D_val` | chosen on the diagnostic split and gated on validation instead: the best of 16 near-null edits at 128 examples is kept 1 time in 20 (2K) and 2 (50K), against 7 and 12 chosen and gated on one set; a real repair keeps its power, and the whole loop keeps and rolls back as before; experiment 02 | extension |

- **Splitting validation in two is the weaker remedy.** It halves
  the gate: a half-point repair on the small model is kept 14 times
  in 20 instead of 20 at 512 examples. And on the 50K model one
  near-null candidate gains 1.76 points on both halves of validation
  (+0.2 on test), so halves keeps it 17 times in 20. Extension.
- **Not removed:** a single near-null edit still passes a gate of 32
  to 128 examples once or twice in 20, and those lose on test.
  That is the gate on small sets (above), not the choice.

## Sagas 3 to 6

Not yet run (docs/plan.md).
