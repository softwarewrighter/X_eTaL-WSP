# X_eTaL-WSP tasks. Recipes call scripts/*.sh, which hold the logic and
# work without just too. `just` alone lists the recipes.

set positional-arguments

# List the recipes
default:
    @just --list

# The gate: toolchain, templates, libraries, experiments, languages, spelling, CHANGES.md, markdown
gate:
    scripts/gate.sh

# Get X_eTaL-ML at XETAL_ML_COMMIT and the X_eTaL and X_eTaL-libraries it pins (work/), build xetal (bin/xetal)
xetal:
    @scripts/toolchain.sh

# Move the pin to a committed, pushed ref of ../X_eTaL-ML (default HEAD); then just gate and commit XETAL_ML_COMMIT
pin ref="HEAD":
    scripts/pin.sh "$1"

# The commits in use and the binary's own report
xetal-version:
    @scripts/toolchain.sh >/dev/null
    @echo "X_eTaL-ML        $(cat XETAL_ML_COMMIT)"
    @echo "X_eTaL           $(cat work/xetal-ml/XETAL_COMMIT)"
    @echo "X_eTaL-libraries $(cat work/xetal-ml/XETAL_LIBRARIES_COMMIT)"
    @bin/xetal --version

# Check the toolchain: builds, answers, reports its commit; Stats, NN, Check and Matrix load
check-xetal:
    scripts/check-toolchain.sh

# Evaluate an expression with every library on XETAL_PATH: just eval "'+ r_/ 1 2 3"
eval expr:
    @scripts/xt eval -e "$1"

# Run a program with every library on XETAL_PATH (--seed 1, as the tests run): just run prog.xtl
run file:
    @scripts/xt run "$1"

# The library search path: export XETAL_PATH="$(just path)"
path:
    @scripts/libpath.sh

# The libraries with their aliases and summaries
libs:
    @scripts/libs.sh table

# Start a library from templates/Library: just new-lib Model mo: "a network as data"
new-lib name alias summary:
    scripts/new-lib.sh "$1" "$2" "$3"

# Run a library's test programs (or one): just run-lib Model basics
run-lib name prog="":
    @scripts/run-lib.sh "$1" ${2:+"$2"}

# Run a library's demos (or one): just demo-lib Model
demo-lib name prog="":
    @scripts/run-lib.sh --demos "$1" ${2:+"$2"}

# Test one library's baselines
test-lib name:
    scripts/test-libs.sh "$1"

# Accept one library's current output as its baselines (review the diff!)
bless-lib name:
    XETAL_BLESS=1 scripts/test-libs.sh "$1"

# Run every library's ## >> doc examples (or the named ones)
doc-test *names:
    scripts/doc-test.sh "$@"

# The experiments, in order
experiments:
    @scripts/experiments.sh list

# Start an experiment from templates/Experiment: just new-exp 01 find-and-repair "Find and repair" "what it asks"
new-exp num slug title summary:
    scripts/new-experiment.sh "$1" "$2" "$3" "$4"

# Run an experiment's programs (or one): just run-exp 01
run-exp exp prog="":
    @scripts/run-experiment.sh "$1" ${2:+"$2"}

# An experiment as a notebook: each statement, then its output
show-exp exp prog="":
    @scripts/run-experiment.sh --echo "$1" ${2:+"$2"}

# Run an experiment's long program offline into its rec/ (log, summary): just record 01 find-and-repair-50k
record exp prog:
    scripts/record.sh "$1" "$2"

# Test one experiment's baselines
test-exp exp:
    scripts/test-experiments.sh "$1"

# Accept one experiment's current output as its baselines (review the diff!)
bless-exp exp:
    XETAL_BLESS=1 scripts/test-experiments.sh "$1"

# Every library and experiment against its baselines
test:
    scripts/test-libs.sh
    scripts/test-experiments.sh

# American spellings only
check-spelling:
    scripts/check-spelling.sh --self-test
    scripts/check-spelling.sh

# CHANGES.md in the common form
check-changes:
    scripts/check-changes.sh --self-test
    scripts/check-changes.sh

# The paper (arXiv 2611.34612v4) and its text into work/paper/ (not committed)
paper:
    @scripts/paper.sh

# Train a model offline (models/NAME/train.xtl), recording rec/train.log
train-model name:
    @scripts/train-model.sh "$1"
