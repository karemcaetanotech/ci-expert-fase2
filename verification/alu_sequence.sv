`ifndef ALU_SEQUENCE_SV
`define ALU_SEQUENCE_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_sequence extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_sequence)

    function new(string name = "alu_sequence");
        super.new(name);
    endfunction

    virtual task body();
        send_add("add", 1'b1, 32'd10, 32'd20, 32'd0);
        send_add("addi", 1'b0, 32'd10, 32'd99, 32'd3);
    endtask

    local task send_add(
        input string       item_name,
        input logic        use_rs2,
        input logic [31:0] rs1,
        input logic [31:0] rs2,
        input logic [31:0] imm
    );
        alu_item item;

        item = alu_item::type_id::create(item_name);
        start_item(item);
        item.rs1_data = rs1;
        item.rs2_data = rs2;
        item.immediate = imm;
        item.alu_2nd_operand_source = use_rs2;
        item.alu_operation_code = 4'h0;
        finish_item(item);
    endtask
endclass

`endif