# Faults

Seeded, labeled damage to a model's weights, including none.

```
"fa:" u_se< "Faults"
```

`fa:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

## What a fault is

A fault takes a setting, `(seed, strength)`, and a model
([libs/Model](../../Model/docs/README.md)), and gives the damaged model
and its **label**: the kind and the layers hit. The label is for
scoring an experiment only: no detector, operator or router may read
it. Every fault touches one layer's weights and never its bias row;
the seed picks the layer and the place, read by position from
[libs/Tasks](../../Tasks/docs/README.md)' generator, so the same seed
gives the same damage on any machine. The strength is the knob that
sweeps a fault from invisible to obvious.

"Row" and "column" are the paper's (arXiv 2611.34612 v4, which writes
`W x`): a row is one output unit's incoming weights, which is a
**column** of our layout, and a column is one input's outgoing
weights, a row of ours (docs/paper.md, Conventions).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `fa:n_one m` | `(Any a, Num b) => a -> (a, (Char, b))` | no damage: the model, labeled `none`, no layers |
| `(seed, s) fa:e_xtreme m` | `(Int, Float) -> Box Float -> (Box Float, (Char, Int))` | one weight set to s times its layer's largest magnitude, keeping its sign; `extreme` |
| `(seed, b) fa:b_itFlip m` | `(Int, Int) -> Box Float -> (Box Float, (Char, Int))` | one weight with bit b of its exponent flipped (`f_lip`); `bitflip`; refused where `f_lip` refuses |
| `(seed, s) fa:r_ow m` | `(Int, Float) -> Box Float -> (Box Float, (Char, Int))` | one output unit's incoming weights times s (the paper's row); `row` |
| `(seed, s) fa:c_olumn m` | `(Int, Float) -> Box Float -> (Box Float, (Char, Int))` | one input's outgoing weights times s (the paper's column); `column` |
| `(seed, p) fa:p_rune m` | `(Int, Float) -> Box Float -> (Box Float, (Char, Int))` | the fraction p of one layer's weights, at random (not by size), set to 0; `prune` |
| `(seed, s) fa:s_pike m` | `(Int, Float) -> Box Float -> (Box Float, (Char, Int))` | a rank-1 spike: plus s times the layer's Frobenius norm times `u v'`, u and v random unit vectors; `spike` |
| `(f, g) fa:t_wo m` | `(a -> (b, (Char, c)), b -> (d, (Char, c))) -> a -> (d, (Char, c))` | g applied to what f gave; kinds joined by `+`, both layers in order |
| `fa:e_xponent x` | `Float -> Int` | e with `2^e <= |x| < 2^(e+1)`, exactly, for normal nonzero x |
| `b fa:f_lip x` | `Int -> Float -> Float` | x with bit b (0 to 10) of its binary64 exponent field flipped |

`fa:t_wo` takes two faults with their settings given:
`(fa:e_xtreme (3, 20.0), fa:r_ow (2, 8.0)) fa:t_wo m`.

## Bit flips without bit operations

X_eTaL's Float is IEEE-754 binary64: a sign, an 11-bit exponent field
E (biased by 1023) and a 52-bit fraction. Flipping bit b of E adds or
subtracts `2^b` from it, which for a normal number multiplies it by
`2^(2^b)` or divides it by that, and nothing else changes. `f_lip`
computes exactly that product (in two halves, so no intermediate
overflows), which is the stored result bit for bit. It is exact when
x and the result are both normal and finite; it refuses
(`error[flip]`) a 0, a subnormal or a non-finite x, and a flip that
would give an infinity, a NaN or a subnormal, where the true flip
leaves a pattern that is no longer `x` times a power of 2. Only the
exponent's bits are offered: a fraction bit's flip changes a weight
by at most a factor of 2, and a sign flip is `-1` times.

Which bits matter: a weight of magnitude from `2^-15` to 1 has E from
1008 to 1022, binary `0111111xxxx`: bit 10 is 0 and bits 4 to 9 are 1. So
flipping bit 10 multiplies it by `2^1024` (to about `1e307`), the
catastrophic flip of the bit-flip attack literature, while flipping
bits 4 to 9 divides it, and the weight all but vanishes. For binary32
(8 exponent bits, bias 127) the same rule holds for its bits 0 to 7,
and its bit 7 plays bit 10's part; this library flips binary64 only.

X_eTaL has no way to read a Float's bits as an Int (docs/asks.md X1);
this is the workaround, and an exact one for every case it accepts.

## Pruning past half

Past half of a layer's weights at 0, its median magnitude is exactly
0, and the paper's `rho = max|W| / med|W|` as written is a division by
zero: in X_eTaL `error[division-by-zero]`, not infinity
(`../tests/pruned.xtl` pins it, with the median at 40, 50, 51 and 65
percent). `eta` (row norms) stays finite and unremarkable, 1.13 for
the pruned layer of mix2k at 65%, since every output unit keeps about
a third of its weights. docs/paper.md G5 is the choice: `rho := 0`
for a median under `1e-12`, the threshold at which O1 skips a matrix,
so pruning is not O1's to see (the paper's Table S4a: O1 abstains,
O4 repairs).

## The small model under each fault

`../demos/table.xtl` (its output is `../tests/demo-table.out`): test
accuracy of [models/mix2k](../../../models/mix2k/README.md) (0.9453
undamaged), seeds 1 to 3, the layer hit in parentheses:

| Fault | Seed 1 | Seed 2 | Seed 3 |
| ----- | ------ | ------ | ------ |
| none | 0.9453 | 0.9453 | 0.9453 |
| extreme x3 | 0.9482 (2) | 0.8965 (3) | 0.9072 (2) |
| extreme x10 | 0.9424 (2) | 0.6924 (3) | 0.7607 (2) |
| extreme x100 | 0.7119 (2) | 0.4463 (3) | 0.6914 (2) |
| bit flip, bit 2 | 0.9463 (2) | 0.9453 (3) | 0.9414 (2) |
| bit flip, bit 4 | 0.9453 (2) | 0.9453 (3) | 0.9463 (2) |
| bit flip, bit 10 | 0.6299 (2) | 0.4111 (3) | 0.5225 (2) |
| row x3 | 0.9434 (2) | 0.9336 (3) | 0.8945 (2) |
| row x10 | 0.8945 (2) | 0.9180 (3) | 0.5693 (2) |
| column x3 | 0.9180 (2) | 0.9424 (3) | 0.9023 (2) |
| column x10 | 0.8262 (2) | 0.8770 (3) | 0.7568 (2) |
| prune 40% | 0.8398 (2) | 0.8652 (3) | 0.8701 (2) |
| prune 65% | 0.6826 (2) | 0.6826 (3) | 0.7148 (2) |
| prune 90% | 0.3252 (2) | 0.5605 (3) | 0.5977 (2) |
| spike 0.3 | 0.9355 (2) | 0.9473 (3) | 0.9141 (2) |
| spike 1 | 0.7266 (2) | 0.8662 (3) | 0.7773 (2) |
| spike 3 | 0.4531 (2) | 0.6133 (3) | 0.4961 (2) |
| extreme x10 + row x10 | 0.7344 (2, 1) | 0.7627 (3, 3) | 0.7236 (2, 1) |

Chance is 0.25. What it shows: every kind has a strength at which the
damage is invisible in accuracy and one at which it is severe, which
is what experiment 01 needs to sweep detection against; bit 4 is near-harmless for the reason above, and bit 2 scales by
only 16 either way; and seeds 1 to 3 never pick
layer 1 (16 by 32), which experiment 01's seeds must cover.

## Where it comes from

Written for X_eTaL-WSP. The fault kinds are the paper's (Table S4a:
IEEE-754 bit flip, row scale outlier, 65% unstructured pruning;
Table S24d's unseen families: low-rank spectral spike, channel
scaling); their strengths are ours (docs/paper.md G16 to G19).
