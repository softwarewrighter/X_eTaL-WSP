# Tasks

Generated tasks: seeded, pure, the same on every machine.

```
"ta:" u_se< "Tasks"
```

`ta:` is the recommended alias. Run programs through `scripts/xt`
(or the `just` recipes), which puts every library on `XETAL_PATH`.

## How the numbers are made

Every number comes from one random sequence read **by position**:
MINSTD, Park and Miller's Lehmer generator (`s 48271^j mod 2^31 - 1`),
each position computed directly in 31 modular products. So a draw does
not depend on what was drawn before it or in what order, a split can
be made without the others, and everything is integer arithmetic until
the last division: the same bits on macOS and Linux (docs/plan.md
W10). Normal noise is Irwin-Hall (four uniforms summed, centered,
scaled to variance 1): no transcendental function, so no platform's
`log` or `cos` enters the data; its tails stop at `2 sqrt 3`.

Why not Random's counter API (`r:s_amples`), which is order-free too:
it was about 0.2 ms a draw, and a task of 4,000 examples needs a
quarter of a million (docs/asks.md L1). Since L1 landed (X_eTaL-libraries
891e78b, at our pin) it is about 11 us a draw: 256,000 in 2.8 s,
against 1.4 s here. Tasks keeps MINSTD: faster still, and switching
would change the data the committed models were trained on.

Positions used by `c_lusters`, for seed s: the centers at 1 to `c d`,
example e's center at `2^20 + e`, its noise (`g_auss` positions
`(e - 1) d + 1` to `e d`) at uniform positions from `2^24`. Different
seeds start the one sequence at different states.

## The splits

Four disjoint windows of the example numbers (docs/plan.md W7): train
1 to 2048, diagnostic 2049 to 2304, validation 2305 to 2816, test 2817
to 3840. Only a report reads test.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `ta:l_ehmer (s, j)` | `(Int, Int) -> Int` | MINSTD from state s at positions j (from 0): `s 48271^j mod 2^31 - 1` |
| `seed ta:u_niform j` | `Int -> Int -> Float` | the seed's uniform numbers in (0, 1) at positions j |
| `seed ta:g_auss j` | `Int -> Int -> Float` | the seed's j-th (from 1) standard normal number, approximately (Irwin-Hall of four) |
| `(seed, d, k, c, s) ta:c_lusters (j0, n)` | `(Int, Int, Int, Int, Float) -> (Int, Int) -> (Float, Int)` | examples j0 + 1 to j0 + n: d inputs, k classes, c centers uniform in `[-1, 1]^d` given to the classes in turn, noise of standard deviation s; inputs (a row each) and labels (1 to k) |
| `ta:s_izes @` | `Num a => Unit -> a` | the split sizes: 2048 256 512 1024 |
| `ta:i_ndices i` | `Int -> Int` | the example numbers of split i (1 train, 2 diagnostic, 3 validation, 4 test) |
| `task ta:s_plit i` | `(Int, Int, Int, Int, Float) -> Int -> (Float, Int)` | split i of a `c_lusters` task |
| `ta:m_ix2k @` | `(Num a, Num b, Num c, Num d) => Unit -> (a, b, c, d, Float)` | the small model's task: seed 1, 16 inputs, 4 classes, 16 centers, noise 0.5 |
| `ta:m_ix50k @` | `(Num a, Num b, Num c, Num d) => Unit -> (a, b, c, d, Float)` | the 50K model's task: seed 2, 32 inputs, 10 classes, 40 centers, noise 0.7 |

## The mix2k task

Each of the 4 classes is the union of 4 Gaussian clusters, so no
straight line separates them: a linear model (Learn's softmax
regression) reaches 75.6% on validation, the 16-32-32-4 ReLU network
of [models/mix2k](../../../models/mix2k/README.md) 94.7%.

## Examples

```
      ta:l_ehmer (1, 0 1 2 10000)
1 48271 182605794 399268537
      (X, y) := (1, 3, 2, 4, 0.1) ta:c_lusters (0, 5)
      y
1 2 1 2 1
      3 t_ake ta:i_ndices 4
2817 2818 2819
```

`399268537` at position 10,000 from state 1 is the check the C++
standard sets for `std::minstd_rand`.

## Demos

- [`demos/mix2k.xtl`](../demos/mix2k.xtl): the task, its splits'
  class counts, the first examples.

## Where it comes from

Written for X_eTaL-WSP. MINSTD: S. K. Park and K. W. Miller (1988),
with the multiplier 48271 they recommended in 1993; C++ ships it as
`std::minstd_rand`, whose standard requires the 10,000th value from
state 1 to be 399268537.
