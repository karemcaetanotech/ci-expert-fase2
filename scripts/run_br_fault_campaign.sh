#!/usr/bin/env bash

set -u

cd "$(dirname "$0")/.."

sim="results/branch_uvm/fault_build/simv"
out="results/branch_uvm/fault_campaign_rs1_zero"

if [[ ! -x "$sim" ]]; then
    echo "ERROR: Simulator not found."
    exit 1
fi

if [[ -d "$out" ]]; then
    echo "ERROR: Campaign directory already exists."
    exit 1
fi

mkdir -p "$out"

for op in BEQ BNE BLT BGE BLTU BGEU
do
    case "$op" in
        BEQ) txn=0 ;;
        BNE) txn=10 ;;
        BLT) txn=20 ;;
        BGE) txn=30 ;;
        BLTU) txn=40 ;;
        BGEU) txn=50 ;;
    esac

    mkdir -p "$out/$op"

    for bit in $(seq 0 31)
    do

        "$sim" \
            +UVM_TESTNAME=br_test \
            +ntb_random_seed=42 \
            +FAULT_TXN="$txn" \
            +RS1_FAULT_BIT="$bit" \
            -l "$out/$op/bit_${bit}.log" \
            > "$out/$op/bit_${bit}.console" 2>&1

        status=$?

        echo "BIT=$bit EXIT=$status" \
            >> "$out/$op/execution_status.txt"

    done

    echo "COMPLETED: $op"

done

echo "FAULT CAMPAIGN COMPLETED"
