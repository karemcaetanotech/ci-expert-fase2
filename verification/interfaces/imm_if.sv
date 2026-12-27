interface imm_if(input logic clk);

    logic valid;
    logic [31:0] instruction;
    logic [2:0] immediate_type;
    logic [31:0] immediate_output;

endinterface
