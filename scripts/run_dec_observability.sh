#!/usr/bin/env bash

set -u

cd "$(dirname "$0")/.."

sim="results/decoder_uvm/extended_build/simv"
out="results/decoder_uvm/observability_$(date +%Y%m%d_%H%M%S)"

if [[ ! -x "$sim" ]]; then
    echo "ERROR: Simulator not found."
    exit 1
fi

mkdir -p "$out"

for level in baseline registers full
do
    mkdir -p "$out/$level"

    opts=()

    case "$level" in
        registers)
            opts+=(+CHECK_REGISTERS)
            ;;
        full)
            opts+=(+CHECK_REGISTERS +CHECK_ALU_CONTROL)
            ;;
    esac

    echo "===== LEVEL: $level ====="

    for bit in $(seq 0 31)
    do
        "$sim" \
            +UVM_TESTNAME=dec_test \
            +ntb_random_seed=42 \
            +INSTR_FAULT_BIT="$bit" \
            "${opts[@]}" \
            -l "$out/$level/bit_${bit}.log" \
            > "$out/$level/bit_${bit}.console" 2>&1

        status=$?

        echo "BIT=$bit EXIT=$status" \
            >> "$out/$level/execution_status.txt"

        grep 'TOTAL=' "$out/$level/bit_${bit}.log" \
            | tail -1
    done
done

echo "CAMPAIGN COMPLETED: $out"
