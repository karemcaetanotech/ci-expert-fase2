interface dec_if(input logic clk);

    logic valid;
    logic [31:0] instruction;

    logic [10:0] class_flags;
    logic [2:0] immediate_type;
    logic illegal_instruction;

    logic [4:0] rd_address;
    logic [4:0] rs1_address;
    logic [4:0] rs2_address;
    logic [3:0] alu_operation;


endinterface
