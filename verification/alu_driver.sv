
`ifndef ALU_DRIVER_SV
`define ALU_DRIVER_SV

import uvm_pkg::*;
`include "uvm_macros.svh"

class alu_driver extends uvm_driver #(alu_item);
    `uvm_component_utils(alu_driver)

    virtual alu_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual alu_if)::get(
            this, "", "vif", vif)) begin
            `uvm_fatal("ALU_DRIVER",
                       "Interface alu_if nao configurada.")
        end
    endfunction

    task run_phase(uvm_phase phase);
        alu_item item;

        vif.valid = 1'b0;

        forever begin
            seq_item_port.get_next_item(item);

            @(negedge vif.clk);

            vif.rs1_data = item.rs1_data;
            vif.rs2_data = item.rs2_data;
            vif.immediate = item.immediate;
            vif.alu_2nd_operand_source =
                item.alu_2nd_operand_source;
            vif.alu_operation_code =
                item.alu_operation_code;

            vif.valid = 1'b1;

            @(posedge vif.clk);

            @(negedge vif.clk);
            vif.valid = 1'b0;

            seq_item_port.item_done();
        end
    endtask
endclass

`endif
