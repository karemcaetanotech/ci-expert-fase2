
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

        // Operacoes com registradores

        send_operation("ADD",  4'h0, 1, 10, 20, 0);
        send_operation("SUB",  4'h8, 1, 10, 3, 0);
        send_operation("AND",  4'h7, 1, 12, 10, 0);
        send_operation("OR",   4'h6, 1, 12, 10, 0);
        send_operation("XOR",  4'h4, 1, 12, 10, 0);
        send_operation("SLL",  4'h1, 1, 1, 4, 0);

        send_operation("SRL", 4'h5, 1,
                       32'h8000_0000, 1, 0);

        send_operation("SRA", 4'hD, 1,
                       32'h8000_0000, 1, 0);

        send_operation("SLT", 4'h2, 1,
                       32'hFFFF_FFFF, 1, 0);

        send_operation("SLTU", 4'h3, 1,
                       32'hFFFF_FFFF, 1, 0);

        // Operacoes com imediato

        send_operation("ADDI", 4'h0, 0, 10, 99, 3);
        send_operation("ANDI", 4'h7, 0, 12, 0, 10);
        send_operation("ORI",  4'h6, 0, 12, 0, 10);
        send_operation("XORI", 4'h4, 0, 12, 0, 10);

        send_operation("SLTI", 4'h2, 0,
                       32'hFFFF_FFFF, 0, 1);

        send_operation("SLTIU", 4'h3, 0,
                       32'hFFFF_FFFF, 0, 1);

        send_operation("SLLI", 4'h1, 0, 1, 0, 4);

        send_operation("SRLI", 4'h5, 0,
                       32'h8000_0000, 0, 1);

        send_operation("SRAI", 4'hD, 0,
                       32'h8000_0000, 0, 1);

        // Casos de borda

        send_operation("ADD_CARRY", 4'h0, 1,
                       32'hFFFF_FFFF, 1, 0);

        send_operation("SLL_ZERO", 4'h1, 1,
                       32'h1234_5678, 0, 0);

        send_operation("SLLI_31", 4'h1, 0,
                       1, 0, 31);

    endtask

    local task send_operation(
        input string       item_name,
        input logic [3:0]  op,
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
        item.alu_operation_code = op;

        finish_item(item);

    endtask

endclass

`endif
