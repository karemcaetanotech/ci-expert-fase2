#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

for mode in uniform balanced hybrid
do
    opts=()
    vectors=1000

    case "$mode" in
        uniform)
            opts+=(+RANDOM_ONLY)
            ;;
        balanced)
            opts+=(+RANDOM_ONLY +BALANCED_RANDOM)
            ;;
        hybrid)
            opts+=(+BALANCED_RANDOM)
            vectors=933
            ;;
    esac

    for seed in 7 42 123
    do
        out="results/branch_uvm/${mode}_1000_seed_${seed}"

        mkdir -p "$out"

        echo "===== $mode | SEED=$seed ====="

        results/branch_uvm/simv \
            +UVM_TESTNAME=br_test \
            +NUM_VECTORS="$vectors" \
            +ntb_random_seed="$seed" \
            "${opts[@]}" \
            -cm line+cond+branch+tgl \
            -cm_dir "$out/coverage.vdb" \
            -l "$out/simulation.log" \
            > "$out/console.log" 2>&1

        grep -E 'TOTAL=|Functional coverage:|UVM_ERROR :|UVM_FATAL :|CPU Time:' \
            "$out/simulation.log"

    done
done

echo "EXPERIMENTS COMPLETED"
