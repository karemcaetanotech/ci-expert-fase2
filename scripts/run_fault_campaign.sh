#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

OUT="results/fault_injection/campaign_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

for bit in $(seq 0 31); do
    echo "Injecting fault at bit $bit"

    results/alu_uvm/simv \
        +UVM_TESTNAME=alu_test \
        +FAULT_INJECTION \
        +FAULT_BIT="$bit" \
        +ntb_random_seed=42 \
        -l "$OUT/bit_${bit}.log" \
        > "$OUT/bit_${bit}.out" 2>&1
done

echo "Fault campaign completed."
echo "Results: $OUT"
