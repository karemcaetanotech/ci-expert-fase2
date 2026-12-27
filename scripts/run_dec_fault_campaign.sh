#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

out="results/decoder_uvm/fault_campaign"

mkdir -p "$out"

for bit in $(seq 0 31)
do
    echo "Injecting instruction fault at bit $bit"

    results/decoder_uvm/fault_build/simv \
        +UVM_TESTNAME=dec_test \
        +INSTR_FAULT_BIT="$bit" \
        +ntb_random_seed=42 \
        -l "$out/bit_${bit}.log" \
        > /dev/null 2>&1 || true
done

echo "Decoder fault campaign completed."
