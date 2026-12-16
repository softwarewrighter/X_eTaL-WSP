# mix50k: the 50K model

A 32-160-160-128-10 ReLU network, 52,938 numbers in four weight
matrices, the size of the paper's smallest model (an MLP of 50K
parameters with 4 matrices, its Tables S21 and S24a; its own task and
layout are not given). It is trained on the generated mix50k task
(libs/Tasks: 32 inputs, 10 classes, each class 4 Gaussian clusters,
noise 0.7) and has the same four splits as the small model. It is too
slow for the gate: experiments on it are recorded runs (`rec/` in each
experiment).

| File | What |
| ---- | ---- |
| [`train.xtl`](train.xtl) | the training program (X_eTaL; Adam by X_eTaL-ML's Net and Optim in minibatches of 256, 1,200 steps, the rate warmed up to 0.003 over 50 steps then a cosine to 0; seed 1 for the weights, the task's seed 2 for the data) |
| `mix50k.txt` | the trained weights, Model's text form (`mo:l_oad`; 1.1 MB) |
| [`rec/train.log`](rec/train.log) | the run's output, after a header naming the pin, the machine and the time |
| [`rec/result.txt`](rec/result.txt) | the accuracy on each split; the gate checks the committed weights against its test figure (libs/Model `tests/mix50k.xtl`) |

## The run

| | Train | Diagnostic | Validation | Test |
| - | ----- | ---------- | ---------- | ---- |
| examples | 2,048 | 256 | 512 | 1,024 |
| this network | 1.0 | 0.9023 | 0.8770 | 0.8535 |
| linear (softmax regression, 300 steps at 0.5) | 0.6162 | | 0.5293 | |

- Before training, Net's gradient matched central differences of the
  loss on 12 numbers (3 a layer, biases included; 256 examples) to
  9.1e-7 relative.
- Cost: 921,600 FPE (1,200 steps of 256 examples, a forward 1 and a
  backward 2 each); 5,675 s (95 minutes) on an M1 Max, about 4.5 s a
  step.
- Validation reaches 0.877 by step 400 and stays there; the training
  loss falls to 3.9e-4. As with the small model, it is past the point
  where more training helps, with 2,048 examples for 52,938 numbers.
  Its validation and test accuracy (0.877, 0.854) leave room for an
  edit to be seen to help or harm.

## Running it again

```bash
just train-model mix50k   # about 95 minutes; rewrites mix50k.txt and rec/
just test-lib Model       # the committed weights against rec/result.txt
```

The program uses only X_eTaL and the pinned libraries, so it runs the
same way on Linux (the Intel server, plan W10).
