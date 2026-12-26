`ifndef ALU_SCOREBOARD_SV
`define ALU_SCOREBOARD_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(alu_scoreboard)

    uvm_analysis_imp #(alu_item, alu_scoreboard) analysis_export;

    int unsigned total_tests = 0;
    int unsigned passed_tests = 0;
    int unsigned failed_tests = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
    endfunction

    function logic [31:0] calculate_expected(alu_item item);

        logic [31:0] a;
        logic [31:0] b;
        logic [31:0] expected;

        a = item.rs1_data;

        b = item.alu_2nd_operand_source ?
            item.rs2_data : item.immediate;

        case (item.alu_operation_code[2:0])

            3'b000:
                expected = item.alu_operation_code[3] ?
                           a - b : a + b;

            3'b001:
                expected = a << b[4:0];

            3'b010:
                expected = ($signed(a) < $signed(b)) ?
                           32'd1 : 32'd0;

            3'b011:
                expected = (a < b) ? 32'd1 : 32'd0;

            3'b100:
                expected = a ^ b;

            3'b101: begin
                if (item.alu_operation_code[3])
                    expected = $signed(a) >>> b[4:0];
                else
                    expected = a >> b[4:0];
            end

            3'b110:
                expected = a | b;

            3'b111:
                expected = a & b;

            default:
                expected = 32'hxxxxxxxx;

        endcase

        return expected;

    endfunction

    function void write(alu_item item);

        logic [31:0] expected;

        total_tests++;

        expected = calculate_expected(item);

        if (!$isunknown(expected) &&
            item.alu_output === expected) begin

            passed_tests++;

            `uvm_info("ALU_SCOREBOARD",
                $sformatf(
                    "PASS | OP=%h EXPECTED=%h ACTUAL=%h",
                    item.alu_operation_code,
                    expected,
                    item.alu_output),
                UVM_MEDIUM)

        end else begin

            failed_tests++;

            `uvm_error("ALU_SCOREBOARD",
                $sformatf(
                    "FAIL | OP=%h EXPECTED=%h ACTUAL=%h",
                    item.alu_operation_code,
                    expected,
                    item.alu_output))

        end

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("ALU_SCOREBOARD",
            $sformatf(
                "TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                total_tests,
                passed_tests,
                failed_tests),
            UVM_NONE)

        if (total_tests == 0)
            `uvm_error("ALU_SCOREBOARD",
                       "Nenhuma transacao verificada.")

    endfunction

endclass

`endif