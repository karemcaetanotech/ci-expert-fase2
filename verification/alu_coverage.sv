
`ifndef ALU_COVERAGE_SV
`define ALU_COVERAGE_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_coverage extends uvm_subscriber #(alu_item);

    `uvm_component_utils(alu_coverage)

    logic [3:0] op;
    logic       source;
    logic [31:0] operand_b;

    covergroup alu_cg;

        option.per_instance = 1;

        // Cobertura das operacoes

        cp_operation: coverpoint op {
            bins ADD  = {4'h0};
            bins SUB  = {4'h8};
            bins SLL  = {4'h1};
            bins SLT  = {4'h2};
            bins SLTU = {4'h3};
            bins XOR  = {4'h4};
            bins SRL  = {4'h5};
            bins SRA  = {4'hD};
            bins OR   = {4'h6};
            bins AND  = {4'h7};

            illegal_bins unsupported =
                default;
        }

        // Origem do segundo operando

        cp_source: coverpoint source {
            bins immediate = {0};
            bins register_operand = {1};
        }

        // Cruzamento entre operacao e origem

        operation_source_cross:
            cross cp_operation, cp_source {

            ignore_bins sub_immediate =
                binsof(cp_operation.SUB) &&
                binsof(cp_source.immediate);
        }

        // Cobertura dos deslocamentos

        cp_shift_amount:
            coverpoint operand_b[4:0]
            iff (op inside {4'h1, 4'h5, 4'hD}) {

            bins zero = {0};
            bins intermediate = {[1:30]};
            bins maximum = {31};
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        alu_cg = new();
    endfunction

    function void write(alu_item item);

        op = item.alu_operation_code;

        source = item.alu_2nd_operand_source;

        operand_b = source
            ? item.rs2_data
            : item.immediate;

        alu_cg.sample();

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("ALU_COVERAGE",
            $sformatf(
                "Functional coverage: %0.2f%%",
                alu_cg.get_inst_coverage()),
            UVM_NONE)

    endfunction

endclass

`endif
