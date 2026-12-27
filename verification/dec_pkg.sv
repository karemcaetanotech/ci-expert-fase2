package dec_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "sequences/dec_item.sv"
    `include "sequences/dec_sequence.sv"
    `include "agents/dec_sequencer.sv"
    `include "agents/dec_driver.sv"
    `include "agents/dec_monitor.sv"
    `include "env/dec_scoreboard.sv"
    `include "env/dec_coverage.sv"
    `include "agents/dec_agent.sv"
    `include "env/dec_env.sv"
    `include "tests/dec_test.sv"

endpackage
