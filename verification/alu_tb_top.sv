
`timescale 1ns/1ps

module alu_tb_top;

    import uvm_pkg::*;
    import alu_pkg::*;

    `include "uvm_macros.svh"

    // Geracao do clock
    logic clk = 1'b0;

    always #5 clk = ~clk;

    // Interface SystemVerilog
    alu_if vif(clk);

    // Design Under Test
    alu_wrapper dut (
        .rs1_data(vif.rs1_data),
        .rs2_data(vif.rs2_data),
        .immediate(vif.immediate),
        .alu_2nd_operand_source(
            vif.alu_2nd_operand_source),
        .alu_operation_code(
            vif.alu_operation_code),
        .alu_output(vif.alu_output)
    );

    // Configuracao e inicializacao do UVM
    initial begin

        uvm_config_db#(virtual alu_if)::set(
            null,
            "uvm_test_top.env.agent.*",
            "vif",
            vif
        );

        run_test("alu_test");

    end

    // Protecao contra simulacao infinita
    initial begin
        int num_vectors;
        time timeout_ns;

        num_vectors = 1000;

        if ($value$plusargs("NUM_VECTORS=%d", num_vectors)) begin
            if (num_vectors <= 0)
                $fatal(1, "Invalid number of vectors.");
        end

        timeout_ns = 100000 + (64'd40 * num_vectors);

        $display("Simulation timeout: %0d ns", timeout_ns);

        #(timeout_ns * 1ns);
        $fatal(1, "Simulation timeout.");
    end

endmodule
