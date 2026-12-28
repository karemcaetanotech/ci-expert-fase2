#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

out="${1:-results/rvx_integration_reproduced}"

if [[ -d "$out" ]]; then
    echo "ERROR: Output directory already exists."
    exit 1
fi

mkdir -p "$out"

python3 scripts/gen_rvx_integration_program.py

vcs -full64 -sverilog \
    -timescale=1ns/1ps \
    -debug_access+all \
    rtl/rvx_core.v \
    verification/tb/rvx_integration_tb.sv \
    -top rvx_integration_tb \
    -Mdir="$out/csrc" \
    -o "$out/simv" \
    -l "$out/compile.log"

for n in 0 1 3 7
do
    "$out/simv" \
        +MEM_WAIT="$n" \
        +TRACE \
        -l "$out/wait_${n}.log"

    grep -q 'TOTAL=6 | PASSED=6 | FAILED=0' \
        "$out/wait_${n}.log"
done

echo "INTEGRATED REGRESSION PASSED"
