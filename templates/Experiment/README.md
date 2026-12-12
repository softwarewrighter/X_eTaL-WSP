# __NUM__ __TITLE__

__SUMMARY__

Class: **conceptual**

(One of the classes in docs/plan.md: exact, numerical, conceptual,
extension, negative. Say beside it what in the paper this corresponds
to, and how ours differs.)

## Question

What the experiment asks, and what result would answer it either way.

## Setup

The model, the data and its splits, the faults or tasks, the seeds,
what each arm does, and what is measured (with its cost in FPE).

## Run

```bash
just run-exp __NUM__        # the experiment's programs
just test-exp __NUM__       # check its baselines
```

## Results

What the pinned run (`reg/`) shows, beside the paper's numbers where
they are comparable in kind.

## Limits

What it does not show.
