interface alu_if (input logic clk);
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] immediate;
    logic        alu_2nd_operand_source;
    logic [3:0]  alu_operation_code;
    logic [31:0] alu_output;
    logic valid = 1'b0;
endinterface