# Asks

What this repository needs from the repositories it builds on and
does not have at the pin, and the bugs it finds in them. This
repository never changes them: each ask is filed here and taken to the
repository it is for; the code here uses the workaround named, and the
workaround goes when the ask lands at the pin (`XETAL_ML_COMMIT`, and
through it X_eTaL and X_eTaL-libraries).

Each entry: status (not yet taken, taken, landed, declined), kind
(feature, bug, speed), what needs it, why, a minimal example, and the
workaround meanwhile. Ids: X1, X2, ... for X_eTaL; M1, ... for
X_eTaL-ML; L1, ... for X_eTaL-libraries.

| # | Status | Kind | Ask | Needed by | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| L1 | not yet taken | speed | Random: `r:s_amples` (the counter API, order-free) at about 0.2 ms a draw; 4,000 draws take 0.8 s, a task of a quarter of a million draws close to a minute | libs/Tasks (Saga 1 step 3) | Tasks reads MINSTD by position (31 modular products per draw, vectorized): 300,000 uniforms in 2.3 s |

## Offers

What this repository builds that may belong upstream once settled:

- The operators O1 to O4 and the verifier (`libs/Edit`, `libs/Verify`,
  Sagas 1 and 2) to X_eTaL-ML, as the closed-form editing library
  X_eTaL-fine-tuning asked it for (its ask FM9, "not planned").
