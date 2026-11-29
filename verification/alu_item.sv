`ifndef ALU_ITEM_SV
`define ALU_ITEM_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_item extends uvm_sequence_item;
    rand logic [31:0] rs1_data;
    rand logic [31:0] rs2_data;
    rand logic [31:0] immediate;
    rand logic        alu_2nd_operand_source;
    rand logic [3:0]  alu_operation_code;
         logic [31:0] alu_output;

    `uvm_object_utils(alu_item)

    function new(string name = "alu_item");
        super.new(name);
    endfunction
endclass

`endif