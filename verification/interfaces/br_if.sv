interface br_if(input logic clk);

    logic valid;
    logic [31:0] instruction;
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    logic is_branch;
    logic is_jump;
    logic condition_satisfied;
    logic take_branch;

endinterface
