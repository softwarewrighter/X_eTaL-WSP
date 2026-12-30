Saga 2 step 6: subspace (docs/paper.md, Stage 2, Eq. 1; plan W5).
- libs/Subspace, test-first: leading directions by subspace iteration (products and mx:o_rthonormal), Qkeep, the generalized problem max tr(U^T S U) subject to U^T A U = I and Qkeep^T U = 0, FisherGate by solves alone, rank-r excision. Each checked against Matrix Jacobi (s_vd, e_igenvalues) on cases of width 16 or less only.
- Convergence and its cost (iterations, FPE, wall time) reported at the widths of both models.
Done when every function agrees with the Jacobi check on small cases and runs at width 160 in seconds.