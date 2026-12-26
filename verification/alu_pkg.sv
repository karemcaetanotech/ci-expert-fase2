
`ifndef ALU_PKG_SV
`define ALU_PKG_SV

package alu_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "sequences/alu_item.sv"
    `include "sequences/alu_sequence.sv"
    `include "sequences/alu_random_sequence.sv"
    `include "agents/alu_sequencer.sv"
    `include "agents/alu_driver.sv"
    `include "agents/alu_monitor.sv"
    `include "env/alu_scoreboard.sv"
    `include "env/alu_coverage.sv"
    `include "agents/alu_agent.sv"
    `include "env/alu_env.sv"
    `include "tests/alu_test.sv"

endpackage

`endif
