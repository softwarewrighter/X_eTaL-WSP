# Model

A ReLU network as a value: forward with every layer's input, the FPE it
cost, loss, accuracy, text save and load.

```
"mo:" u_se< "Model"
```

`mo:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

## The value

A model is a vector of boxed layers in X_eTaL-ML's NN layout: from i
inputs to o outputs an `(i + 1)` by `o` matrix whose last row is the
bias, applied to a batch of one example per row as `x nn:d_ense wb`.
ReLU follows every layer but the last; the last gives logits, and
softmax lives in the loss. Nothing is hidden in it, so an edit is a
new value made with `mo:w_ith`, and the original is still there to
roll back to (docs/plan.md W8).

### The paper's layout, transposed

The paper (arXiv 2611.34612 v4) writes a layer `W x` with examples as
**columns** and `W` of shape `dout x din`. Here examples are **rows**
and a layer's weights (all rows of `wb` but the last) are `din x dout`:
the paper's `W` transposed. So:

| The paper | Here |
| --------- | ---- |
| row i of W: output unit i's incoming weights | column i of the weights |
| `eta` (Stage 1) and O1's row cap `tau_r`: norms of rows | norms of **columns** of the weights (bias row excluded) |
| the layer input X, `D x N` | `d_isclose k s_elect ins` from `mo:t_race`, `N x D` |
| Gram `X X'` | `X' X` here (`o_\ X` times X) |

[docs/paper.md](../../../docs/paper.md) ("Conventions") lists every
operator in both layouts.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `seed mo:i_nit sizes` | `Int -> Int -> Box Float` | a network through the widths (inputs first, classes last): He (Init) for each ReLU layer, Xavier for the last, layer k drawn as `(seed, k)`; biases 0 |
| `mo:s_izes m` | `Box a -> Int` | the widths |
| `mo:p_arams m` | `Box a -> Int` | how many numbers, biases included |
| `k mo:l_ayer m` | `Any a => Int -> Box a -> a` | layer k (from 1), its bias the last row |
| `(k, wb) mo:w_ith m` | `(Int, a) -> Box a -> Box a` | the model with layer k replaced (same shape, else `error[shape]` naming it); m unchanged |
| `m mo:l_ogits x` | `Box Float -> Float -> Float` | the last layer's outputs, one row per example |
| `m mo:t_race x` | `Box Float -> Float -> (Box Float, Float, Int)` | every layer's input (boxed, x first), the logits, and the cost in FPE (one per example, paper section 4.1) |
| `y mo:l_osses z` | `Int -> Float -> Float` | each example's cross-entropy at its label (1 to k), from logits, stably |
| `y mo:c_orrect z` | `Num a => Int -> a -> Float` | 1.0 where the largest logit is the label (the first, on a tie), else 0.0 |
| `y mo:a_ccuracy z` | `Num a => Int -> a -> Float` | the fraction correct |
| `mo:t_ext m` | `Box a -> Char` | the model as text: `mlp` and the widths, then a line per layer, row by row; each number reads back as the same Float |
| `mo:p_arse t` | `Char -> Box Float` | the model `t_ext` wrote; `error[shape]` if the numbers do not fill the widths |
| `m mo:s_ave! path` | `Box a -> Char -> Char` | `t_ext` written to the file; gives the path |
| `mo:l_oad path` | `Char -> Box Float` | the model a file holds |

Per-example losses and correctness, not only their means, because
Stage 4 compares an edit with the original example by example (its
paired gain and z score).

## Examples

From `../tests/basics.xtl`:

```
      m := 7 mo:i_nit 5 6 4 3
      mo:p_arams m
79
      (ins, z, fpe) := m mo:t_race X        # X: 9 examples of 5 inputs
      m_ix '{ b -> s_hape d_isclose b } m_ap ins
9 5
9 6
9 4
      fpe
9
      m m_atch mo:p_arse mo:t_ext m
1
```

`../tests/gradient.xtl` checks Net's backpropagation (what trains the
models) against central differences of `mo:l_osses`, and
`../tests/mix2k.xtl` that the committed small model gives exactly the
accuracy its training recorded.

## Demos

- [`demos/trace.xtl`](../demos/trace.xtl): the small model on the
  diagnostic split: each layer's input, the FPE, accuracy, mean loss,
  and the share of ReLU units off.

## Where it comes from

Written for X_eTaL-WSP, on X_eTaL-ML's NN (dense layers, softmax),
Activations (ReLU) and Init (He, Xavier); the layout is NN's, and
`mo:l_ogits` gives the same numbers as Net's `n_etwork<` for the same
spec (checked).
