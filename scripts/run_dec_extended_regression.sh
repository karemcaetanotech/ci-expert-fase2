#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

sim="results/decoder_uvm/extended_build/simv"
out="${1:-results/decoder_uvm/extended_regression_equal_budget}"

if [[ ! -x "$sim" ]]; then
    echo "ERROR: Compile the extended decoder first."
    exit 1
fi

if [[ -d "$out" ]]; then
    echo "ERROR: Output directory already exists."
    exit 1
fi

mkdir -p "$out"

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
            vectors=958
            ;;
    esac

    for seed in 7 42 123
    do
        "$sim" \
            +UVM_TESTNAME=dec_test \
            +NUM_VECTORS="$vectors" \
            +ntb_random_seed="$seed" \
            +CHECK_REGISTERS \
            +CHECK_ALU_CONTROL \
            "${opts[@]}" \
            -l "$out/${mode}_seed_${seed}.log"
    done
done

echo "REGRESSION COMPLETED: $out"
