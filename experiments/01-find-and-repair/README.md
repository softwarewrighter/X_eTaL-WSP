# 01 Find and repair

Stage 1's static scores locate a damaged matrix and O1 repairs it,
with no data; and what O1 does to an undamaged model.

Class: **conceptual**

It corresponds to the paper's Table S21 (O1 finds the damaged matrix,
top-1, from the 50K MLP up; the 50K model has 4 matrices and costs 40
FPE) and Table S4a (DINOv2: a bit flip and a row outlier repaired by
O1, and O1 abstaining on 65% pruning). Ours is the small model
(models/mix2k: 16-32-32-4, three matrices, test accuracy 0.945) under
libs/Faults' faults. It is not the paper's models, faults or numbers.
The 50K model (models/mix50k) repeats it as a recorded run.

## Question

Without data and without the label, does S_anom name the damaged
matrix? Does O1 on that matrix recover the accuracy, at each of the
paper's `t` (6, 10, 14; `t_r` 2.5)? How does detection depend on a
fault's strength? Does O1 change an undamaged model (the false
positives)? Faults the scores were not designed for are included: an
amplified column (one input's weights) and a rank-1 spectral spike.

## Setup

- **Model:** models/mix2k. **Data:** the test split of libs/Tasks'
  `m_ix2k`, 1024 examples, read only by the report (W7). Nothing here
  chooses on accuracy; choosing `t` on validation is Stage 4 (step 6).
- **Faults (libs/Faults):** none, an extreme weight (x10, x100), an
  exponent bit flip (bit 10, bit 4), a row (the paper's: one output
  unit) x10, a column x10, pruning (40%, 65%), a spike (3), and an
  extreme weight plus a row together.
- **Seeds:** 1, 2, 9, 10, 11, 16 in the table. They damage layers 2,
  3, 1, 3, 1, 2, so each layer twice. The detection sweep uses seeds 1
  to 20.
- **Arm:** `ed:l_ocate` gives `k*` and S_anom(`k*`). "Flagged" is over
  Algorithm S2's 4.0. O1 (`ed:r_epair`) is applied to `k*` at `t` = 6,
  10 and 14 *whether flagged or not*, to show what O1 does there;
  Algorithm S2 applies it only when flagged.
- **Cost:** the scores and O1 are 0 FPE. Each accuracy is a report's
  forward pass over the test split.

| Program | What |
| ------- | ---- |
| `01-find-and-repair.xtl` | per fault and seed: layer hit, layer named, score, flagged, accuracy damaged and after O1 at each `t` |
| `detection.xtl` | per fault and strength, out of 20 seeds: named, named and flagged, refused |
| `healthy.xtl` | the undamaged model: scores, and O1 on each layer at `t` 2 to 14 and `t_r` 1 to 2 |

## Run

```bash
just run-exp 01             # the experiment's programs (about 45 s)
just run-exp 01 detection   # one of them
just record 01 find-and-repair-50k   # a 50K program, offline (about 30 min), into rec/
just test-exp 01            # check its baselines
```

## Results

From the pinned run (`reg/`). Accuracies are test accuracy; the
undamaged model has 0.945 and chance is 0.25.

**Find and repair** (6 seeds; `reg/01-find-and-repair.out`):

| Fault | Named | Flagged | Damaged | After O1, t = 6 | t = 10 | t = 14 |
| ----- | ----- | ------- | ------- | --------------- | ------ | ------ |
| none | - | 0 of 6 (1.25) | 0.945 | 0.945, unchanged | unchanged | unchanged |
| extreme x10 | 6 | 6 | 0.692 to 0.942 | 0.920 to 0.949 | 0.877 to 0.947 | 0.824 to 0.948 |
| extreme x100 | 6 | 6 | 0.446 to 0.841 | 0.920 to 0.949 | 0.877 to 0.947 | 0.824 to 0.948 |
| bitflip bit 10 | 6 | 6 | 0.411 to 0.837 | 0.920 to 0.949 | 0.877 to 0.947 | 0.824 to 0.948 |
| bitflip bit 4 | 2 (by chance) | 0 | 0.944 to 0.947 | unchanged | unchanged | unchanged |
| row x10 | 6 | 6 | 0.757 to 0.918 | 0.918 to 0.947 | 0.919 to 0.947 | 0.926 to 0.947 |
| column x10 | 6 | 4 | 0.705 to 0.916 | 0.853 to 0.923 | 0.798 to 0.916 | 0.770 to 0.916 |
| prune 40% | 6 | 2 | 0.795 to 0.893 | 0.755 to 0.907 | 0.784 to 0.893 | 0.795 to 0.893 |
| prune 65% | 2 (by chance) | 0 | 0.567 to 0.687 | unchanged (skipped) | unchanged | unchanged |
| spike 3 | 6 | 0 (1.05 to 3.25) | 0.453 to 0.674 | 0.451 to 0.715 | 0.449 to 0.698 | 0.449 to 0.698 |
| extreme + row | 6 (one of the two) | 4 | 0.682 to 0.866 | 0.756 to 0.938 | 0.756 to 0.935 | 0.757 to 0.931 |

- **Extreme weights and bit flips are found every time and repaired
  to within 2.5 points** at `t = 6` (seed 2, the output layer, is the
  worst: 0.920). Once clipped to `t med|W|`, a weight 10 times, 100
  times or 1e307 times too large is the same, so the three rows repair
  identically. A smaller `t` repairs better here: on the output layer
  `t = 14` leaves 0.824. Which `t` to keep is Stage 4's choice (G4,
  step 6).
- **Row outliers:** found and flagged every time; the row cap recovers
  them to 0.918 to 0.947 at every `t`.
- **Columns, which the paper's scores were not designed for:** always
  named, but flagged only 4 of 6 times. The output layer's two column
  faults score 2.89 and 2.14. O1 recovers part (0.853 to 0.923 at
  `t = 6`) and less at larger `t`: it bounds the scaled entries but
  cannot restore them.
- **Spikes, also outside the design:** the spiked layer is named every
  time but never flagged (at most 3.25). O1 does little: from -0.2 to
  +4.1 points.
- **Pruning:** at 65% S_anom names the pruned layer only by chance (rho is 0
  there by G5), and O1 skips it, as the paper's O1 abstains (Table
  S4a). At 40% the pruned layer's median falls, so rho rises: **2 of 6
  are flagged**, the wrong operator for the fault. On those two, O1
  changes accuracy by +1.0 and +0.2 points; on an unflagged one
  (seed 11), O1 at `t = 6` would cost 4.0 points.
- **The undamaged model is never flagged** (S_anom 1.25), and O1 at
  every `t` leaves it exactly unchanged.

**Detection against strength** (20 seeds; `reg/detection.out`), as
named / named and flagged:

| Strength | extreme | row | column | spike |
| -------- | ------- | --- | ------ | ----- |
| 1.5 (spike 0.1) | 13 / 0 | 12 / 0 | 10 / 0 | 7 / 0 |
| 2 (spike 0.3) | 20 / 0 | 18 / 0 | 17 / 0 | 10 / 0 |
| 3 (spike 1) | 20 / 0 | 20 / 0 | 18 / 0 | 18 / 0 |
| 5 (spike 3) | 20 / 7 | 20 / 8 | 20 / 7 | 20 / 0 |
| 10 | 20 / 20 | 20 / 20 | 20 / 18 | 20 / 5 |

- **Ranking succeeds long before the threshold does.** From x2 or x3
  the damaged layer is the most anomalous, but S_anom passes 4.0 only
  near x5 and always by x10. A spike is ranked first from strength 1
  and almost never passes.
- **Bit flips:** bit 10 is named and flagged 19 of 20 times; one is
  refused (a weight of magnitude 1 or more, whose bit 10 is already
  set). Bits 1 to 3 are named at about chance (7 to 9 of 20), never
  flagged. For a typical weight those bits are mostly set already, so
  flipping them shrinks it, which is invisible and harmless
  (libs/Faults).
- **Pruning:** 40% is named 20 of 20 and flagged 5 of 20. That is the
  false trigger above. 65% is named 5 of 20 (rho 0, eta barely moves)
  and 90% 15 of 20 (eta rises), never flagged.

**The undamaged model** (`reg/healthy.out`): rho is 3.37, 4.22, 2.90
per layer; eta 1.33, 1.25, 1.02; S_anom 1.07, 1.25, 0.86.

| Setting | Weights changed (layers 1, 2, 3) | Test accuracy |
| ------- | -------------------------------- | ------------- |
| `t` 6, 10, 14 (`t_r` 2.5) | 0, 0, 0 | 0.945, unchanged |
| `t` 5 | 0, 0, 0 | unchanged |
| `t` 4 | 0, 4, 0 | 0.945 |
| `t` 3 | 3, 41, 0 | 0.946, 0.946 |
| `t` 2 | 74, 189, 17 | 0.937, 0.939, 0.942 |
| `t_r` 1.25 (`t` 14) | 16, 0, 0 | 0.946 |
| `t_r` 1.0 (`t` 14) | 256, 512, 64 | 0.944, 0.940, 0.945 |

No false positive at the paper's settings: the largest weight is 4.2
medians, under the smallest `t`, and the largest row norm 1.33
medians, under 2.5. Even clipping at 2 medians costs under a point.

## The 50K model (recorded)

The same three programs on models/mix50k (52,938 numbers, four
matrices, test accuracy 0.854, chance 0.10), as recorded runs in
`rec/` (`just record 01 find-and-repair-50k`; the logs name the pin
and machine). Eight seeds, two a layer (1, 2, 3, 4, 12, 13, 14, 15).
From `rec/find-and-repair-50k.summary`, which `rec/find-and-repair-50k.awk`
makes from the log (the gate checks that it does):

| Fault | Named | Flagged | Damaged | After O1, t = 6 | t = 10 | t = 14 |
| ----- | ----- | ------- | ------- | --------------- | ------ | ------ |
| none | - | 0 of 8 | 0.854 | unchanged | unchanged | unchanged |
| extreme x10 | 8 | 8 | 0.629 to 0.855 | 0.853 to 0.857 | 0.847 to 0.857 | 0.824 to 0.857 |
| extreme x100 | 8 | 8 | 0.331 to 0.854 | 0.853 to 0.857 | 0.847 to 0.857 | 0.824 to 0.857 |
| bitflip bit 10 | 8 | 8 | 0.309 to 0.855 | 0.853 to 0.857 | 0.847 to 0.857 | 0.824 to 0.857 |
| bitflip bit 4 | 2 (by chance) | 0 | 0.852 to 0.855 | unchanged | unchanged | unchanged |
| row x10 | 8 | 8 | 0.653 to 0.840 | 0.715 to 0.854 | 0.734 to 0.856 | 0.758 to 0.855 |
| column x10 | 8 | 8 | 0.545 to 0.804 | 0.753 to 0.848 | 0.669 to 0.833 | 0.577 to 0.816 |
| prune 40% | 8 | 0 | 0.683 to 0.785 | 0.669 to 0.774 | 0.683 to 0.784 | 0.683 to 0.785 |
| prune 65% | 2 (by chance) | 0 | 0.473 to 0.663 | unchanged (skipped) | unchanged | unchanged |
| spike 3 | 8 | 3 | 0.359 to 0.651 | 0.379 to 0.655 | 0.365 to 0.673 | 0.368 to 0.691 |
| extreme x10 + row x10 | 8 | 6 | 0.642 to 0.855 | 0.633 to 0.854 | 0.634 to 0.854 | 0.635 to 0.854 |

- **What held:** extreme weights and bit-10 flips are found every time
  and repaired to within 0.1 point of the undamaged model at `t = 6`.
  The undamaged model is never flagged (S_anom at most 1.10) and O1
  leaves it exactly unchanged at every `t` from 4 up
  (`rec/healthy-50k.log`; at `t = 3` it changes 0 to 63 weights a layer
  and accuracy by at most 0.1 point).
- **What moved:** the column fault is flagged 8 of 8 here (4 of 6 on
  the small model), and 40% pruning is never flagged (2 of 6 on the
  small model): with four matrices the median over matrices is less
  swayed by one. Row outliers recover less completely (0.715 at worst).
- **Spikes stay out of reach:** ranked first every time, flagged 3 of
  8, and O1 changes accuracy by at most 4 points when it acts.
- **Detection against strength** (`rec/detection-50k.log`, 20 seeds):
  the threshold is passed from x5 for extreme (16 of 20) and row (19
  of 20) faults, but only 2 of 20 for columns at x5 and 18 at x10;
  spikes pass 4 of 20 at strength 3 and 12 of 20 at 10. Bit-10 flips
  are flagged 20 of 20. Pruning is never flagged at 40, 65 or 90%.

## What failed

- The column and spike faults are found by ranking but not by the 4.0
  threshold, so Algorithm S2 would leave them alone, or pass them to
  its later operators.
- 40% pruning trips the anomaly threshold in 5 of 20 seeds and sends
  O1 to a fault it cannot fix.
- The paper's rho as written cannot score a layer pruned past half
  (division by zero). Our G5 (score 0) is needed to run at all.
- The first version of eta overflowed on a bit-10 flip (a squared
  1e307 is infinite), making S_anom NaN on every layer. Norms are now
  computed column by column with each column scaled by its largest
  magnitude first (libs/Edit).

## Limits

- Two models, both on generated cluster tasks: three matrices in the
  small one (each median over matrices is the middle one, G6), four in
  the 50K one.
- Neither model is heavy-tailed (He initialization, some hundreds of steps of
  Adam). The no-false-positive result says nothing yet about the
  heavy-tailed healthy weights the paper warns of (docs/plan.md,
  Traps).
- Accuracies are on 1024 test examples, six seeds; no confidence
  intervals. The acceptance rule is Stage 4's (step 6).
- The paper's top-1 claim at scale (Table S21, up to 12B) is not
  tested here.
