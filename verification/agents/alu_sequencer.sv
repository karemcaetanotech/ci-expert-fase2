`ifndef ALU_SEQUENCER_SV
`define ALU_SEQUENCER_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_sequencer extends uvm_sequencer #(alu_item);

    `uvm_component_utils(alu_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass

`endif