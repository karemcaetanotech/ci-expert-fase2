
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

results/alu_uvm/simv \
    +UVM_TESTNAME=alu_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -cm line+cond+branch+tgl \
    -cm_dir results/alu_uvm/coverage.vdb \
    -l results/alu_uvm/simulation.log

echo "Simulation completed."
