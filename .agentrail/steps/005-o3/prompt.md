Saga 2 step 5: o3 (docs/paper.md, Stage 3, O3).
- Test-first: moment matching, W_new = W G, b_new = b + W c, G = diag(s_clean / (s_shift + eps)), c = mu_clean - G mu_shift; exact inversion of a per-feature affine shift as the property; unlabeled data only.
- Experiment 06: shifts and scales it fixes, and shifts it cannot (a rotation, a label shift, a shift within clusters), each through Stage 4, with no shift as the control; the shift score against S2 tau_shift 0.08.
Done when O3 undoes an affine input shift on both models and its failures are reported with their class.