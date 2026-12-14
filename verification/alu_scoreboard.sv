
`ifndef ALU_MONITOR_SV
`define ALU_MONITOR_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_monitor extends uvm_monitor;

    `uvm_component_utils(alu_monitor)

    virtual alu_if vif;

    uvm_analysis_port #(alu_item) analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual alu_if)::get(
            this, "", "vif", vif)) begin

            `uvm_fatal("ALU_MONITOR",
                       "Interface alu_if nao configurada.")
        end
    endfunction

    task run_phase(uvm_phase phase);

        alu_item item;

        forever begin

            @(posedge vif.clk);

            if (vif.valid === 1'b1) begin

                item = alu_item::type_id::create(
                    "observed_item");

                item.rs1_data = vif.rs1_data;
                item.rs2_data = vif.rs2_data;
                item.immediate = vif.immediate;

                item.alu_2nd_operand_source =
                    vif.alu_2nd_operand_source;

                item.alu_operation_code =
                    vif.alu_operation_code;

                item.alu_output = vif.alu_output;

                `uvm_info("ALU_MONITOR",
                    $sformatf(
                        "OP=%h RS1=%h RS2=%h IMM=%h SRC=%b RESULT=%h",
                        item.alu_operation_code,
                        item.rs1_data,
                        item.rs2_data,
                        item.immediate,
                        item.alu_2nd_operand_source,
                        item.alu_output),
                    UVM_MEDIUM)

                analysis_port.write(item);

            end
        end
    endtask

endclass

`endif
