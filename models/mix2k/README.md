# mix2k: the small model

A 16-32-32-4 ReLU network, 1,732 numbers, trained on the generated
mix2k task (libs/Tasks: 16 inputs, 4 classes, each class 4 Gaussian
clusters). The model Saga 1 damages and repairs; small enough that
every experiment on it runs in the gate. The paper's smallest model is
an MLP of 50K parameters (its Table S21, S24a); ours of 50K comes in
Saga 1 step 7.

| File | What |
| ---- | ---- |
| [`train.xtl`](train.xtl) | the training program (X_eTaL; full-batch Adam by X_eTaL-ML's Net and Optim, 600 steps at 0.01; seed 1 for the weights, the task's seed 1 for the data) |
| `mix2k.txt` | the trained weights, Model's text form (`mo:l_oad`) |
| [`rec/train.log`](rec/train.log) | the run's output, after a header naming the pin, the machine and the time |
| [`rec/result.txt`](rec/result.txt) | the accuracy on each split, which the gate checks the committed weights against (libs/Model `tests/mix2k.xtl`) |

## The run

| | Train | Diagnostic | Validation | Test |
| - | ----- | ---------- | ---------- | ---- |
| examples | 2,048 | 256 | 512 | 1,024 |
| this network | 1.0 | 0.9609 | 0.9473 | 0.9453 |
| linear (softmax regression, 300 steps at 0.5) | 0.7739 | | 0.7559 | |

- Before training, Net's gradient matched central differences of the
  loss on 9 weights (biases included) to 1.2e-7 relative.
- Cost: 3,686,400 FPE (600 steps of 2,048 examples, a forward 1 and a
  backward 2 each); 654 s on an M1 Max.
- Validation is flat from step 100 (0.949) to 600 (0.947) while the
  training loss falls to 2.4e-4: the network is past the point where
  more training helps, and its logits are large and confident. That is
  kept, not tuned away: a real trained model is often like this, and
  the repairs must cope.

## Running it again

```bash
just train-model mix2k    # about 11 minutes; rewrites mix2k.txt and rec/
just test-lib Model       # the committed weights against rec/result.txt
```

The data are integer arithmetic until the last step (libs/Tasks), so
the inputs are the same bits on any machine; training uses `exp` and `log`, whose last bits can differ
between platforms' math libraries, so a run on Linux may end a few
ulps away. The committed weights are what every experiment reads.
