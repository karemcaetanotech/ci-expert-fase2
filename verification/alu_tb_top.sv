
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


    // Controlled transient single-bit fault injection
    initial begin : fault_injection
        logic [31:0] original_value;
        logic [31:0] faulty_value;
        int fault_bit;

        if ($test$plusargs("FAULT_INJECTION")) begin
            wait (vif.valid === 1'b1);
            #1ns;

            original_value = dut.alu_2nd_operand;
            fault_bit = 0;

            if ($value$plusargs("FAULT_BIT=%d", fault_bit)) begin
                if (fault_bit < 0 || fault_bit > 31)
                    $fatal(1, "Invalid fault bit.");
            end

            faulty_value = original_value ^ (32'h1 << fault_bit);

            $display("[FAULT_INJECTION] Bit=%0d", fault_bit);

            force dut.alu_2nd_operand = faulty_value;

            $display("[FAULT_INJECTION] Original=%h Faulty=%h",
                     original_value, faulty_value);

            @(posedge clk);
            #1ns;

            release dut.alu_2nd_operand;

            $display("[FAULT_INJECTION] Fault released");
        end
    end

endmodule
