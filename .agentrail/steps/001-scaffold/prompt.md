Saga 1 step 1: scaffold (docs/plan.md, decisions W1 to W4, Layout). Make this repository build and check itself.
- CLAUDE.md is a verbatim copy of X_eTaL's: keep its agentrail, git and warnings sections, replace everything about implementing the language (rules, components, spec cases, gates, trains, lanes) with this repository's own overview, rules and commands. AGENTS.md stays a symlink to it.
- Pins and fetch scripts adapted from ../X_eTaL-RSI (xetal.sh, xetal-libraries.sh) and ../X_eTaL-fine-tuning (xetal-ml.sh, libpath.sh): XETAL_COMMIT, XETAL_ML_COMMIT, XETAL_LIBRARIES_COMMIT. Check that the three pins agree (X_eTaL-ML pins its own X_eTaL and libraries).
- scripts/xt, run/test/new for libs and experiments, doc-test, gate.sh, a justfile, templates/Library and templates/Experiment, .gitignore, rust-toolchain.toml only if needed. NO Python: the siblings' .py scripts and inline Python are rewritten in bash or left out (say which in the commit).
- README.md (what, how to run; no dates or saga numbers), CHANGES.md, docs/asks.md.
- Commit LICENSE, COPYRIGHT, CLAUDE.md, AGENTS.md too. docs/research.pdf: the repository is public, so ask the user before committing it.
Done when a fresh clone runs `just gate` green with a trivial library and experiment made from the templates, and no file here is Python, Ruby or JavaScript.
