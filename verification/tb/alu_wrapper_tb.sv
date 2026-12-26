`timescale 1ns/1ps

module alu_wrapper_tb;
    logic [31:0] rs1_data, rs2_data, immediate, alu_output;
    logic        alu_2nd_operand_source;
    logic [3:0]  alu_operation_code;
    int failures = 0;

    alu_wrapper dut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .immediate(immediate),
        .alu_2nd_operand_source(alu_2nd_operand_source),
        .alu_operation_code(alu_operation_code),
        .alu_output(alu_output)
    );

    task automatic check(
        input string       name,
        input logic [3:0]  op,
        input logic        use_rs2,
        input logic [31:0] a, b, imm, expected
    );
        rs1_data = a;
        rs2_data = b;
        immediate = imm;
        alu_2nd_operand_source = use_rs2;
        alu_operation_code = op;
        #1;

        if (alu_output !== expected) begin
            failures++;
            $display("FAIL %s: esperado=%h obtido=%h",
                     name, expected, alu_output);
        end else begin
            $display("PASS %s: %h", name, alu_output);
        end
    endtask

    initial begin
        // Nome, código, usa rs2?, rs1, rs2, imediato, esperado.
        check("ADD",  4'h0, 1, 10, 20, 0, 30);
        check("ADDI", 4'h0, 0, 10, 99, 3, 13);
        check("SUB",  4'h8, 1, 10,  3, 0,  7);
        check("AND",  4'h7, 1, 12, 10, 0,  8);
        check("OR",   4'h6, 1, 12, 10, 0, 14);
        check("XOR",  4'h4, 1, 12, 10, 0,  6);
        check("SLL",  4'h1, 1,  1,  4, 0, 16);
        check("SRL",  4'h5, 1, 32'h8000_0000, 1, 0, 32'h4000_0000);
        check("SRA",  4'hD, 1, 32'h8000_0000, 1, 0, 32'hC000_0000);
        check("SLT",  4'h2, 1, 32'hFFFF_FFFF, 1, 0, 1);
        check("SLTU", 4'h3, 1, 32'hFFFF_FFFF, 1, 0, 0);
        // Operações com imediato. O seletor 0 faz a ALU usar imm.
        // Nome, código, seletor, rs1, rs2, imm, esperado.
        check("ANDI",  4'h7, 0, 12, 0, 10, 8);
        check("ORI",   4'h6, 0, 12, 0, 10, 14);
        check("XORI",  4'h4, 0, 12, 0, 10, 6);
        check("SLTI",  4'h2, 0, 32'hFFFF_FFFF, 0, 1, 1);
        check("SLTIU", 4'h3, 0, 32'hFFFF_FFFF, 0, 1, 0);
        check("SLLI",  4'h1, 0, 1, 0, 4, 16);
        check("SRLI",  4'h5, 0, 32'h8000_0000, 0, 1, 32'h4000_0000);
        check("SRAI",  4'hD, 0, 32'h8000_0000, 0, 1, 32'hC000_0000);

        // Casos de borda.
        check("ADD descarta carry", 4'h0, 1, 32'hFFFF_FFFF, 1, 0, 0);
        check("SLL por 0 bits",     4'h1, 1, 32'h1234_5678, 0, 0, 32'h1234_5678);
        check("SLLI por 31 bits",   4'h1, 0, 1, 0, 31, 32'h8000_0000);
        if (failures != 0)
            $fatal(1, "%0d teste(s) falharam.", failures);

        $display("PASS: os 22 testes passaram.");
        $finish;
    end
endmodule