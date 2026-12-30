# Verify

Stage 4: keep an edit only if it gains on held-out data, else roll
back to the original.

```
"ve:" u_se< "Verify"
```

`ve:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

## The rule (v4 of arXiv 2611.34612, Stage 4, Algorithm S2)

Keep the edited model iff, on the validation set:

- the mean per-example gain is at least `tau_gain`,
- `z = mean / (SE + 1e-9)` is at least `z_min` (SE the sample standard
  deviation over root n), and
- the retention change is at least `-eps_ret`;

otherwise return the original. Since a model is a value (plan W8),
rolling back is returning the other name.

Units: a gain is in **points**, 100 for an example the edit fixes and
-100 for one it breaks (docs/paper.md G7); the retention change is the
change of accuracy on the retention set, in points too. A setting is
`(tau_gain, z_min, eps_ret)` in those units. The paper's O1 setting is
`(1.0, 1.0, 3.0)` with eps_ret read as a fraction of accuracy (0.03 is
3 points), or `(1.0, 1.0, 0.03)` read as points (G1, G2). The
validation set is never the test set (plan W7).

The first check that fails is the reason: `empty` (no validation
examples: nothing runs), `non-finite` (the edited model gives an
infinity or NaN on either set), `too few` (one example: no SE),
`gain`, `z`, `retention`; or `kept`.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `(y, zo) ve:g_ains ze` | `(Int, a) -> b -> Float` | per-example gains (points) of logits ze over zo |
| `(tau, zmin, eps) ve:d_ecide (d, r)` | `(Float, Float, Float) -> (Float, Float) -> (Int, Char, Float)` | the decision on gains d and retention change r: (keep, reason, numbers) |
| `(s, (Xv, yv), (Xr, yr)) ve:v_erify (o, e)` | `... -> (Box Float, Box Float) -> (Box Float, (Int, Char, Float))` | Stage 4 on the original o and the edited e: (e if kept else o, decision) |
| `(s, val, ret) ve:c_hoose (o, cs)` | `... -> (Box Float, Box (Box Float)) -> (Box Float, (Int, Char, Float), Int)` | the best of a vector of candidates by mean gain on validation (first on a tie), then Stage 4 on it: (model, decision, index) |
| `(s, sel, val, ret) ve:p_ick (o, cs)` | `... -> (Box Float, Box (Box Float)) -> (Box Float, (Int, Char, Float), Int)` | selection apart from the gate: the best of the candidates by mean gain on the selection set sel (first on a tie), then Stage 4 on it with val and ret: (model, decision, index) |
| `n ve:p_art (X, y)` | `Int -> (a, b) -> ((a, b), (a, b))` | a set in two, in order: its first n examples and the rest |

A decision's numbers are: mean gain, SE, z, retention change, n, FPE.
`ve:v_erify` costs one forward pass of each model over each set (2 per
validation and retention example). `ve:c_hoose` adds a pass of the
original and of every candidate over validation, `ve:p_ick` over the
selection set instead. An empty retention
set means no retention check.

## Choosing among candidates

An operator with a grid (O1's `t`, later lambda, alpha, a rank) gives
several candidates. The paper allows choosing among them on the
validation set and gating the winner on the same set: `ve:c_hoose`.
The winner's gain there is then the largest of several noisy gains,
so it is inflated, and near-null edits pass the gate (docs/paper.md
G23, experiment 02). `ve:p_ick` chooses on a selection set and gates
on another; with the two disjoint, the gate's gain is an honest
estimate for the one chosen.

**The rule used here:** choose on the diagnostic split and gate on
the whole validation split, `(s, diag, val, diag) ve:p_ick (o, cs)`.
Where no second set exists, split validation,
`(sel, gate) := n ve:p_art val`, at the price of a gate on fewer
examples. `ve:c_hoose` stays as the paper's rule, for comparison.
The diagnostic split is then both the selection and the retention
set, so the retention change of the one chosen is itself a little
optimistic (G22).

Edge cases (tests/select):

- **The selection set equal to the gate set:** exactly `ve:c_hoose`,
  model, decision, index and FPE.
- **An empty selection set:** the first candidate, gated as ever.
- **One candidate:** Stage 4 on it.
- **An empty gate set:** rolled back as `empty`.
- **A candidate non-finite on the selection set** is never chosen
  over a finite one; with every candidate non-finite the first is
  taken and the gate rolls it back as `non-finite`.

## Edge cases (tests/basics)

- **No variance:** every example fixed gives SE 0 and `z = mean /
  1e-9`, which passes (G3). No gain at all gives z 0 and fails on gain.
- **An empty set:** rolled back as `empty`, not an error, 0 FPE.
- **One example:** `too few`.
- **z_min at both ends of the paper's range:** a z of about 0.82 is
  kept at 0.5 and rolled back at 1.0, about 0.45 is rolled back at
  both, about 1.68 is kept at 1.0.
- **eps_ret read both ways:** a retention loss of 2.5 points is kept
  at 3.0 and rolled back at 0.03.
- **A non-finite output:** a last layer of 1e308 overflows the logits.
  It is rolled back as `non-finite` and the original returned.

## Examples

```
      (1 2, 2 2 r_eshape 0.0 1.0 1.0 0.0) ve:g_ains 2 2 r_eshape 1.0 0.0 1.0 0.0
100.0 0.0
```

## Demos

- [`demos/gate.xtl`](../demos/gate.xtl): on the small model, a repair
  kept (+47 points), undoing it rolled back, and an edit that changes
  nothing rolled back with the model returned as it was.

## Where it comes from

Written for X_eTaL-WSP from v4 of the paper. What the gate catches,
what it misses as validation shrinks, and the optimism of choosing on
it are [experiment 02](../../../experiments/02-keep-or-roll-back/README.md).
