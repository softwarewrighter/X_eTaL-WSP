# Edit

Stage 1's static scores and the operators that edit weights in closed
form: O1, clip and rescale. Later operators (O2 to O4) join it.

```
"ed:" u_se< "Edit"
```

`ed:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

## Layout

Matrices are in [libs/Model](../../Model/docs/README.md)'s layout:
`W` is `din x dout`, so the paper's row of `W` (one output unit's
incoming weights; arXiv 2611.34612 v4 writes `W x`) is a **column**
here. eta and O1's row cap work on our columns. A layer's bias row is
never scored or edited (docs/paper.md G15).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `ed:w_eights k m` | `Int -> Box a -> a` | layer k's weights, its bias row dropped |
| `ed:r_ho W` | `Float -> Float` | `max\|W\| / med\|W\|` over all entries; 0 when `med\|W\|` is under 1e-12 |
| `ed:e_ta W` | `Float -> Float` | the largest column norm over the median column norm (the paper's rows); 0 when that median is under 1e-12 |
| `ed:s_cores m` | `Box Float -> (Float, Float)` | (rho, eta), one each per layer |
| `ed:a_nomaly m` | `Box Float -> Float` | S_anom per layer: `max(rho_k / med_j rho_j, eta_k / med_j eta_j)` |
| `ed:l_ocate m` | `Box Float -> (Int, Float)` | the layer of largest S_anom (the first on a tie) and its score: Algorithm S2's `k*` |
| `t ed:c_lip W` | `Float -> Float -> Float` | W clipped to `+-t med\|W\|`; W itself when `med\|W\|` is under 1e-12 |
| `tr ed:r_escale W` | `Float -> Float -> Float` | each column of norm over `tr` times the median column norm scaled down to it; the rest exactly kept |
| `(t, tr) ed:o_1 W` | `(Float, Float) -> Float -> Float` | O1: the clip, then the rescale |
| `(k, t, tr) ed:r_epair m` | `(Int, Float, Float) -> Box Float -> Box Float` | the model with O1 applied to layer k's weights, its bias row kept |

## The scores (Stage 1, Appendix A)

`rho` and `eta` cost no data and no forward pass (0 FPE). Where a
median is under 1e-12 the ratio is 0, not an error: a layer pruned past
half has `med|W| = 0` exactly, and as written rho divides by it
(docs/paper.md G5; [libs/Faults](../../Faults/docs/README.md)'
`pruned` test pins the error). Scoring it 0 matches O1, which skips
such a matrix, and means S_anom never names a layer for being mostly
zero.

Column norms are computed with each column divided by its largest
magnitude first, so a weight near the largest Float (an exponent bit
10 flip, about 1e307) gives a finite norm. Squared directly it would be
infinite, and S_anom NaN for every layer.

S_anom divides by medians over the model's matrices. The small model
has three, so the median is the middle one (docs/paper.md G6).

## O1 (Table 4, Appendix A)

`W' = clip(W, +-t med|W|)`, skipped when `med|W| < 1e-12`; then any
column over `tr` times the median column norm is scaled down to that
norm. The paper uses `t` in {6, 10, 14} and `tr = 2.5`. It needs no
data.

Properties (`tests/basics`):

- Within its bounds, O1 changes nothing: the result `m_atch`es W.
- The clip is the nearest matrix in the box: no random matrix inside
  `+-t med|W|` is nearer W (squared Frobenius distance). Entries inside
  the box are kept exactly.
- The clip alone is idempotent exactly: it moves only entries above
  the median, so the median stays. The rescale alone is idempotent to
  rounding: a scaled column's norm is the cap to within an ulp.
- **O1 as a whole is not idempotent in general.** The rescale scales
  whole columns down, which can lower `med|W|`, so a second pass clips
  at a lower bound. The test builds one: columns (0.9, 0.9), (0.1, 1),
  (0.1, 1), `t = 1.2`, `tr = 1`. The first pass clips nothing and
  rescales the first column, `med|W|` falls from 0.9 to 0.71, and the
  second pass clips the 1s to 0.85. At the paper's settings on the
  damaged layers of the tests (extreme, row, column, spike) a second
  pass changes nothing beyond rounding.

## Examples

```
      ed:r_ho 2 2 r_eshape 1.0 -2.0 3.0 8.0
3.2
      2.0 ed:c_lip 1.0 -1.0 5.0 -9.0 0.5
1.0 -1.0 2.0 -2.0 0.5
      (6.0, 2.5) ed:o_1 1.0 1.0 1.0 100.0
1.0 1.0 1.0 6.0
```

## Demos

- [`demos/repair.xtl`](../demos/repair.xtl): the small model's scores,
  one weight made 100 times its layer's largest, located, repaired by
  O1 (test accuracy 0.446 to 0.920), and a second O1 changing nothing.

## Where it comes from

Written for X_eTaL-WSP, from v4 of the paper (Stage 1, Table 4,
Appendix A, Algorithm S2 step 1). The study of what the scores find
and what O1 recovers is
[experiment 01](../../../experiments/01-find-and-repair/README.md).
