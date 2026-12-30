# 02 Keep or roll back

Stage 4 keeps an edit only if it gains on held-out data: what it
catches, what it misses, and what it costs.

Class: **conceptual**

It corresponds to the paper's Stage 4 (section 3, Algorithm S2) and to
its claim that the gate returns the original model when an edit does
not help (Table S12: dense noise, where Stage 4 rejects). Ours is the
small model (models/mix2k, test accuracy 0.945) and libs/Verify. The
paper reports no study of the gate itself on shrinking validation sets
or of choosing on it; those parts are ours.

## Question

Does Stage 4 keep good edits and roll back harmful and do-nothing ones?
How does that hold as the validation set shrinks? How optimistic is
the validation gain of the best of several candidates chosen on that
same set, measured against test, and does choosing on a separate set
remove it, at what cost? And can Stage 1, O1 and Stage 4 run
as one program that reads no label, repairing a damaged model and
returning an undamaged one identical?

## Setup

- **Model:** models/mix2k.
- **Splits (libs/Tasks):** validation is split 3 (512 examples).
  Retention is split 2, the diagnostic split (256; G22). Test is split
  4 (1024), read only by the report (W7).
- **Gate:** `(tau_gain, z_min, eps_ret)` = `(1.0, 1.0, 3.0)`: points,
  z_min at the strict end (G1), eps_ret read as a fraction of accuracy
  (3 points; G2). The other ends (z_min 0.5, eps_ret 0.03 points) are
  run beside it.
- **Edits:**
  - Good: O1 (t 6) on faults from libs/Faults.
  - Do-nothing, or nearly: O1 on the undamaged model, a bit-4 flip, a
    small spike.
  - Harmful: O1 on 40% pruning, O1 at t 2, a row x3, undoing a repair,
    a bit-10 flip.
- **Cost:** `ve:v_erify` is 2 FPE per validation and retention
  example, 1536 here. Choosing among three candidates adds 2048 on
  validation (`ve:c_hoose`) or 1024 on the diagnostic split
  (`ve:p_ick`).

| Program | What |
| ------- | ---- |
| `02-keep-or-roll-back.xtl` | each edit through the gate at full validation: reason, gain, z, retention, kept at the other settings, test gain |
| `shrink.xtl` | each edit, kept out of 20 random validation subsets of 512 to 16 examples, z_min 1.0 and 0.5 |
| `optimism.xtl` | the best of K of 16 near-null candidates chosen on n validation examples: validation gain against test gain, kept, kept and losing on test |
| `select.xtl` | choosing on one set and gating on another, against choosing and gating on one: false keeps of near-null edits, and the power a real repair keeps |
| `loop.xtl` | detect, O1 at t 6, 10, 14 chosen on the diagnostic split, verify on validation: one program, on damaged models and the undamaged one |

## Run

```bash
just run-exp 02             # the experiment's programs (about 90 s)
just run-exp 02 loop        # one of them
just record 02 loop-50k     # a 50K program, offline (about 10 min), into rec/
just test-exp 02            # check its baselines
```

## Results

From the pinned run (`reg/`). Gains are in points.

**Through the gate** (512 validation examples; `reg/02-keep-or-roll-back.out`):

| Edit | Reason | Gain | z | Retention | Test gain |
| ---- | ------ | ---- | - | --------- | --------- |
| O1 on extreme x100 (seed 2) | kept | +47.27 | 21.07 | +43.75 | +47.36 |
| O1 on extreme x100 (seed 9) | kept | +22.85 | 12.04 | +25.39 | +22.27 |
| O1 on a bit-10 flip (seed 11) | kept | +36.72 | 17.22 | +30.86 | +33.30 |
| O1 on row x10 (seed 16) | kept | +11.13 | 7.19 | +12.89 | +13.48 |
| O1 on column x10 (seed 1) | kept | +7.23 | 6.13 | +7.42 | +8.40 |
| O1 on extreme x10 (seed 1) | kept | +1.17 | 2.13 | +1.56 | +0.39 |
| O1 on the undamaged model | gain | 0 | 0 | 0 | 0 |
| a bit-4 flip as an edit | gain | 0 | 0 | 0 | 0 |
| a spike of 0.15 as an edit | gain | -0.39 | -1.00 | -1.17 | +0.10 |
| O1 on prune 40% (seed 11) | gain | -3.12 | -3.05 | -3.12 | -4.00 |
| O1 at t 2, undamaged | gain | -0.78 | -1.27 | -1.17 | -0.59 |
| a row x3 as an edit | gain | -0.39 | -0.63 | +0.39 | -0.20 |
| undoing a repair | gain | -47.27 | -21.07 | -43.75 | -47.36 |
| a bit-10 flip as an edit | non-finite | | | | |

Every good edit is kept, every other is rolled back, and the decision
agrees with the sign of the test gain except the spike (-0.39 on
validation, +0.10 on test, rolled back). The other ends of the paper's
ranges give the same decisions on every line. Retention never decides
anything here: validation and retention come from the same
distribution, so an edit that gains on one gains on the other. A
bit-10 flip makes the logits infinite, and the gate refuses it before
computing a gain.

**As validation shrinks** (`reg/shrink.out`): kept out of 20 at
z_min 1.0 / 0.5.

| Edit (gain on all 512) | 512 | 256 | 128 | 64 | 32 | 16 |
| ---------------------- | --- | --- | --- | -- | -- | -- |
| O1 on extreme x100 (+47.3) | 20/20 | 20/20 | 20/20 | 20/20 | 20/20 | 20/20 |
| O1 on column x10 (+7.2) | 20/20 | 20/20 | 20/20 | 19/20 | 8/16 | 6/14 |
| O1 on extreme x10 (+1.2) | 20/20 | 12/12 | 9/10 | 3/11 | 2/7 | 1/6 |
| O1 on the undamaged model (0) | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |
| a spike of 0.15 (-0.4) | 0/0 | 0/0 | 0/0 | 0/1 | 0/1 | 0/1 |
| O1 at t 2 (-0.8) | 0/0 | 0/0 | 0/0 | 0/1 | 0/2 | 0/2 |
| O1 on prune 40% (-3.1) | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 |

- **A large repair survives any size.** A 7-point repair is lost about
  half the time at 32 examples.
- **A 1-point repair is a coin toss by 128** and mostly lost below.
  The 1.0 point gain threshold is about one example in 100, so small
  sets cannot see it.
- **Harmful edits:** none is kept at z_min 1.0. At z_min 0.5 and 16
  to 64 examples, one or two in 20 small harmful edits get through.
- **An edit that changes nothing is never kept** (zero gain fails
  tau_gain). It does not matter which model is returned, since they
  are the same.

**The optimism of choosing** (`reg/optimism.out`): 16 candidates
whose test gains run from -0.88 to +0.49 (mean -0.12). Best of K
chosen on n validation examples, 20 trials:

| n | K | Validation gain of the chosen | Its test gain | Kept | Kept, losing on test |
| - | - | ----------------------------- | ------------- | ---- | -------------------- |
| 512 | 1 | -0.07 | +0.13 | 0 | 0 |
| 512 | 4 | +0.29 | +0.02 | 0 | 0 |
| 512 | 16 | +0.59 | -0.10 | 0 | 0 |
| 128 | 1 | -0.27 | +0.13 | 1 | 1 |
| 128 | 4 | +0.59 | +0.01 | 1 | 1 |
| 128 | 16 | +1.13 | -0.06 | 7 | 2 |
| 32 | 1 | +0.16 | +0.13 | 0 | 0 |
| 32 | 4 | +1.41 | +0.05 | 0 | 0 |
| 32 | 16 | +1.56 | +0.08 | 0 | 0 |

- **Choosing inflates the validation gain, and more for more
  candidates and fewer examples:** the best of 16 shows +0.6 at 512,
  +1.1 at 128 and +1.6 at 32 while its test gain stays about 0.
- **At 128 examples and 16 candidates the inflated gain passes the
  gate 7 times in 20.** Two of those lose on test. The gate measured
  on the set it chose on is not a guard against its own choice (plan,
  Traps; W7).
- **At 32 examples none passes:** z is too small, so the z check, not
  tau_gain, is what stops it there.

**Selection apart from the gate** (`reg/select.out`): the same 16
near-null candidates, and a budget of n validation examples spent
four ways. *Joint* chooses and gates on all n (the paper's rule,
`ve:c_hoose`). *Halves* chooses on n/2 and gates on the other n/2.
*Diag* chooses on n/2 examples of the diagnostic split and gates on
the n/2 that halves gates on. *Diag+* chooses as diag and gates on
all n: n/2 more examples, from a split that exists anyway. Kept of 20
trials, then how many of those lose on test:

| n | K | Joint | Halves | Diag | Diag+ |
| - | - | ----- | ------ | ---- | ----- |
| 512 | 4 | 0, 0 | 1, 1 | 1, 0 | 0, 0 |
| 512 | 16 | 0, 0 | 1, 1 | 2, 0 | 0, 0 |
| 128 | 4 | 1, 1 | 1, 1 | 1, 1 | 1, 1 |
| 128 | 16 | 7, 2 | 1, 1 | 1, 1 | 1, 1 |
| 32 | 4 | 0, 0 | 0, 0 | 0, 0 | 0, 0 |
| 32 | 16 | 0, 0 | 0, 0 | 0, 0 | 0, 0 |

The mean gain the gate sees for the best of 16 at 128 examples is
+1.13 chosen jointly and -0.23 to -0.47 chosen apart, against test
gains within 0.13 of 0.

And O1's real grid (t = 6, 10, 14) on four damaged models, kept of 20
as joint / halves / diag / diag+:

| Fault (test gain of t 6, 10, 14) | n = 512 | 128 | 32 |
| -------------------------------- | ------- | --- | -- |
| extreme x100 (+47.4, +43.1, +37.8) | 20/20/20/20 | 20/20/20/20 | 20/20/20/20 |
| column x10 (+8.4, +4.7, +1.9) | 20/20/20/20 | 20/19/19/20 | 9/5/5/8 |
| extreme x10 (+0.4, +0.5, +0.6) | 20/14/14/20 | 9/3/3/9 | 2/0/0/2 |
| prune 40% (-4.0, -1.1, 0.0) | 0/0/0/0 | 0/0/0/0 | 0/0/0/0 |

- **Choosing apart removes the optimism.** The 7 false keeps in 20
  fall to 1, the rate of a single near-null edit through the gate
  (the K = 1 line of the table above).
- **Halving validation costs power.** A half-point repair is kept 14
  times in 20 instead of 20 at 512 examples and 3 instead of 9 at
  128, whichever set the choice was made on.
- **Choosing on the diagnostic split and gating on all of validation
  (diag+) has both:** the false keeps of the separated rules and the
  power of the joint one. It is the rule used from here on (G23).
  With a three-value grid of real repairs the joint rule itself did
  no harm here: the optimism needs many candidates of similar,
  small gain.

**The whole loop** (`reg/loop.out`): Stage 1, O1 at t 6, 10, 14
chosen on the diagnostic split, and Stage 4 on validation, as one
program that reads no label:

| Fault (scoring only) | What the program did | Test before | After |
| -------------------- | -------------------- | ----------- | ----- |
| none | not flagged | 0.945 | 0.945, unchanged |
| extreme x100 (seed 2) | layer 3, t 6, kept | 0.446 | 0.920 |
| extreme x10 (seed 1) | layer 2, t 6, kept | 0.942 | 0.946 |
| bit-10 flip (seed 9) | layer 1, t 6, kept | 0.700 | 0.949 |
| row x10 (seed 11) | layer 1, t 6, kept | 0.757 | 0.918 |
| column x10 (seed 9) | layer 1, t 6, kept | 0.722 | 0.885 |
| column x10 (seed 2) | not flagged | 0.877 | 0.877 |
| prune 40% (seeds 1, 16) | flagged, rolled back (gain) | 0.840, 0.837 | unchanged |
| prune 65% (seed 9) | not flagged | 0.628 | 0.628 |
| spike 3 (seed 1) | not flagged | 0.453 | 0.453 |
| extreme x10 + row x10 | layer 1, t 6, kept | 0.682 | 0.923 |

The undamaged model comes back identical (`m_atch`, the last line of
the output). The 40% pruning that Stage 1 falsely flags (experiment 01)
is caught: no O1 candidate gains, so the model is returned unchanged.
Chosen on the 256 diagnostic examples, the row fault gets t 6 (0.918
after); chosen on the 512 of validation, as before, it got t 14
(0.926). Every keep and roll back is as it was.

## The 50K model (recorded)

The five programs on models/mix50k (test accuracy 0.854), as recorded
runs in `rec/` (`just record 02 loop-50k`; the logs name the pin and
machine).

**The whole loop** (`rec/loop-50k.log`; `rec/loop-50k.summary`, made
from it by `rec/loop-50k.awk`): of 14 models, 8 edited and kept, 5 not
flagged, 1 flagged and rolled back; the undamaged model comes back
identical. This is Saga 1's done condition on the 50K model.

| Fault (scoring only) | What the program did | Test before | After |
| -------------------- | -------------------- | ----------- | ----- |
| none | not flagged | 0.854 | 0.854, unchanged |
| extreme x100 (seed 2) | layer 4, t 6, kept | 0.383 | 0.857 |
| extreme x10 (seed 1) | layer 2, t 6, rolled back (gain) | 0.851 | 0.851 |
| bit-10 flip (seed 9) | layer 2, t 6, kept | 0.503 | 0.856 |
| extreme x100 (seed 13) | layer 1, t 6, kept | 0.636 | 0.855 |
| bit-10 flip (seed 12) | layer 3, t 6, kept | 0.397 | 0.855 |
| row x10 (seed 11) | layer 2, t 6, kept | 0.765 | 0.847 |
| column x10 (seeds 9, 2) | layers 2 and 4, t 6, kept | 0.806, 0.761 | 0.848, 0.847 |
| prune 40% (seeds 1, 16), 65% (seed 9) | not flagged | 0.725, 0.766, 0.508 | unchanged |
| spike 3 (seed 1) | not flagged | 0.508 | 0.508 |
| extreme x10 + row x10 | layer 1, t 14, kept | 0.777 | 0.849 |

**Through the gate** (`rec/keep-or-roll-back-50k.log`): every repair
worth 8 points or more is kept, and the small one (+0.78 on
validation, +0.29 on test) is rolled back for gain. Every harmful or
do-nothing edit is rolled back. A bit-10 flip as an edit stays finite
on this model and is rolled back for its loss (-38.5), not refused.

**As validation shrinks** (`rec/shrink-50k.log`): unlike on the small
model, **harmful edits get through at z_min 1.0** on small sets: O1 on
40% pruning (-0.59 on all 512) is kept 2 times in 20 at 256 examples
and once at 128 and 32; O1 at t 2 and a small spike once each at
sizes from 32 to 128. The 8-point column repair survives to 64 examples and is lost
half the time at 16.

**The optimism of choosing** (`rec/optimism-50k.log`; 16 spikes whose
test gains run from -0.98 to +0.49, mean -0.01):

| n | K | Validation gain of the chosen | Its test gain | Kept | Kept, losing on test |
| - | - | ----------------------------- | ------------- | ---- | -------------------- |
| 512 | 1 | -0.49 | -0.04 | 1 | 0 |
| 512 | 4 | +0.49 | +0.04 | 5 | 0 |
| 512 | 16 | +1.76 | +0.20 | 20 | 0 |
| 128 | 1 | -0.66 | -0.04 | 1 | 1 |
| 128 | 4 | +0.59 | +0.06 | 4 | 1 |
| 128 | 16 | +1.84 | +0.11 | 12 | 3 |
| 32 | 1 | +0.16 | -0.04 | 1 | 1 |
| 32 | 4 | +1.72 | +0.04 | 2 | 1 |
| 32 | 16 | +3.44 | +0.04 | 8 | 3 |

The best of 16 near-null edits passes the gate every time at 512
examples (it is the same candidate each time, worth +0.2 on test, so
nothing is lost), 12 times in 20 at 128 and 8 at 32, with 3 of each
losing on test. Choosing and gating on one set is worse here than on
the small model.

**Selection apart from the gate** (`rec/select-50k.log`): kept of 20,
then how many of those lose on test, for the same four rules:

| n | K | Joint | Halves | Diag | Diag+ |
| - | - | ----- | ------ | ---- | ----- |
| 512 | 4 | 5, 0 | 5, 0 | 2, 1 | 0, 0 |
| 512 | 16 | 20, 0 | 17, 0 | 1, 0 | 0, 0 |
| 128 | 4 | 4, 1 | 1, 0 | 0, 0 | 1, 1 |
| 128 | 16 | 12, 3 | 1, 0 | 0, 0 | 2, 2 |
| 32 | 4 | 2, 1 | 0, 0 | 0, 0 | 1, 1 |
| 32 | 16 | 8, 3 | 0, 0 | 0, 0 | 2, 2 |

| Fault (test gain of t 6, 10, 14) | n = 512 | 128 | 32 |
| -------------------------------- | ------- | --- | -- |
| extreme x100 (+47.5, +46.6, +44.1) | 20/20/20/20 | 20/20/20/20 | 20/20/20/20 |
| column x10 (+5.7, +3.6, +1.9) | 20/20/20/20 | 20/20/20/20 | 15/6/5/13 |
| extreme x10 (+0.3, +0.3, +0.2) | 0/6/6/0 | 7/2/2/6 | 2/0/0/2 |
| prune 40% (+0.2, 0.0, 0.0) | 0/0/0/0 | 1/1/0/0 | 1/0/0/1 |

- **Choosing on the diagnostic split takes the false keeps from 12
  in 20 to 0 to 2** at 128 examples and from 8 to 0 to 2 at 32.
  Those that remain are single near-null edits passing a small gate
  by chance, and they lose on test.
- **Splitting validation does not help at 512 examples:** one
  candidate gains 1.76 points on the whole validation split, in both
  halves, and +0.2 on test. Halves keeps it 17 times in 20, as joint
  does 20; chosen on the diagnostic split it is taken once (diag)
  or never (diag+). Two halves of one split share whatever is
  particular to that split.
- **The power lost to a halved gate** shows on the 6-point column
  repair at 32 examples: 15 and 13 kept on the whole budget, 6 and 5
  on half. The 0.3-point repair is under tau_gain on all 512 and is
  kept only by chance on subsets.

## What failed

- The gate cannot keep a real 1-point repair on fewer than about 128
  validation examples, nor a 7-point one reliably on 32.
- Choosing among candidates on the same validation set and then gating
  on it passed a do-nothing candidate 7 times in 20 at 128 examples.
  Choosing on a separate set (the diagnostic split) brings that to 1
  in 20, the rate of one such edit alone; the paper does not ask for
  it. Splitting validation instead costs a small repair its power.
- Retention as tested here (the same distribution as validation) never
  decided anything, so G2's two readings are not yet told apart on
  real edits. They are told apart only in tests/basics. Experiment 04
  (protected O4) is where retention means something.
- The column fault on the output layer and the spike are not flagged,
  so the loop leaves them damaged (experiment 01, G21).

## Limits

- Two models on generated cluster tasks. Gains are whole examples, so a gain is a multiple
  of 100 / n points.
- The candidates of the optimism study are spikes of one size: a
  family with a narrow spread of true gains.
- No correction for multiple candidates is tried.
