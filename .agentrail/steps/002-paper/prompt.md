Saga 1 step 2: paper (docs/plan.md, The paper). Write docs/paper.md, the specification the code is checked against, from arXiv 2611.34612 v4 (fetch the PDF into work/, not committed: its arXiv license does not allow redistribution; pdftotext reads it).
- Algorithms S1 and S2, Equations 1 to 11, Tables 3, 4 and S1, Propositions 1 to 3, the scope statistics (Eq. 8, 9), in plain ASCII notation and our words, each with the plan step that implements it and (as steps land) the file.
- Every constant, with where it is stated; every gap (z_min and eps_ret are ranges; tau's choice among 6, 10, 14; what rho is when the median is 0; what S2's medians run over) and our choice for it, marked as ours.
- What differs in v1 and is used anyway (OrthGate, the 18-trial blind study).
- Numbers we will compare with conceptually (Tables S4, S8, S10, S12, S24, 14, 15), each with the reason ours is not the same experiment.
- Check again whether github.com/synsis/weight_space_programming exists; if it does, record the commit and license, and ask the user before relying on it.
Done when someone could implement saga 1 and 2 from docs/paper.md alone.
