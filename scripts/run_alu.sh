#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

MODE="${1:-directed}"
NUM_VECTORS="${2:-1000}"
SEED="${3:-42}"

ARGS=()

case "$MODE" in
    directed)
        RUN_NAME="directed_seed_${SEED}"
        ;;
    random)
        RUN_NAME="random_${NUM_VECTORS}_seed_${SEED}"
        ARGS+=(+RANDOM_TEST)
        ARGS+=(+NUM_VECTORS="$NUM_VECTORS")
        ;;
    *)
        echo "Usage: $0 [directed|random] [vectors] [seed]"
        exit 1
        ;;
esac

OUT="results/experiments/${RUN_NAME}"

if [[ -e "$OUT" ]]; then
    echo "Experiment already exists: $OUT"
    exit 1
fi

mkdir -p "$OUT"

results/alu_uvm/simv \
    +UVM_TESTNAME=alu_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    +ntb_random_seed="$SEED" \
    "${ARGS[@]}" \
    -cm line+cond+branch+tgl \
    -cm_dir "$OUT/coverage.vdb" \
    -l "$OUT/simulation.log"

EXPECTED=22

if [[ "$MODE" == "random" ]]; then
    EXPECTED="$NUM_VECTORS"
fi

LOG="$OUT/simulation.log"

if ! grep -Eq "TOTAL=${EXPECTED}[[:space:]]*\|[[:space:]]*PASSED=${EXPECTED}[[:space:]]*\|[[:space:]]*FAILED=0([[:space:]]|$)" "$LOG" ||
   ! grep -Eq '^UVM_ERROR[[:space:]]*:[[:space:]]*0[[:space:]]*$' "$LOG" ||
   ! grep -Eq '^UVM_FATAL[[:space:]]*:[[:space:]]*0[[:space:]]*$' "$LOG" ||
   grep -Eq '^Fatal:|Simulation timeout\.' "$LOG"; then
    echo "ERROR: Simulation failed or incomplete."
    exit 1
fi

echo "Simulation completed successfully."
echo "All $EXPECTED vectors passed."
echo "Results: $OUT"
