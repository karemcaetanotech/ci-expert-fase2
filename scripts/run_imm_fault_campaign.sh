#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

out="results/immediate_uvm/fault_campaign"

mkdir -p "$out"

simv="results/immediate_uvm/fault_build/simv"

for bit in $(seq 0 31)
do
    echo "Injecting fault at bit $bit"

    rc=0

    "$simv" \
        +UVM_TESTNAME=imm_test \
        +FAULT_BIT="$bit" \
        +ntb_random_seed=42 \
        -l "$out/bit_${bit}.log" \
        > /dev/null 2>&1 || rc=$?

    echo "Bit $bit: simulator exit code $rc"
done

echo "Fault campaign completed."
