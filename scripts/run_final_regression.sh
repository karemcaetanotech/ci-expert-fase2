#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

out="results/final_technical_regression"

mkdir -p "$out"

for unit in alu imm dec br
do
    dir="$out/$unit"

    mkdir -p "$dir"

    opts=()

    case "$unit" in
        alu) count=22 ;;
        imm) count=29 ;;
        dec)
            count=42
            opts+=(+CHECK_REGISTERS +CHECK_ALU_CONTROL)
            ;;
        br) count=67 ;;
    esac

    echo "===== COMPILING: $unit ====="

    vcs -full64 -sverilog \
        -ntb_opts uvm-1.2 \
        -timescale=1ns/1ps \
        -debug_access+all \
        -f "scripts/${unit}_files.f" \
        -top "${unit}_tb_top" \
        -Mdir="$dir/csrc" \
        -o "$dir/simv" \
        -l "$dir/compile.log" \
        > "$dir/compile_console.log" 2>&1

    "$dir/simv" \
        +UVM_TESTNAME="${unit}_test" \
        +ntb_random_seed=42 \
        "${opts[@]}" \
        -l "$dir/simulation.log" \
        > "$dir/simulation_console.log" 2>&1

    grep -E 'TOTAL=|Functional coverage:|UVM_ERROR :|UVM_FATAL :' \
        "$dir/simulation.log"

    grep -q "TOTAL=$count | PASSED=$count | FAILED=0" \
        "$dir/simulation.log"

    grep -Eq 'UVM_ERROR[[:space:]]*:[[:space:]]*0([[:space:]]|$)' \
        "$dir/simulation.log"

    grep -Eq 'UVM_FATAL[[:space:]]*:[[:space:]]*0([[:space:]]|$)' \
        "$dir/simulation.log"

done

echo "FINAL UNIT REGRESSION PASSED"
