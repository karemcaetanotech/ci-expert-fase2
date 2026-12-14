
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p results/alu_uvm

vcs \
    -full64 \
    -sverilog \
    -ntb_opts uvm-1.2 \
    -timescale=1ns/1ps \
    -debug_access+all \
    -cm line+cond+branch+tgl \
    -f scripts/alu_files.f \
    -top alu_tb_top \
    -o results/alu_uvm/simv \
    -l results/alu_uvm/compile.log

echo "Compilation completed."
