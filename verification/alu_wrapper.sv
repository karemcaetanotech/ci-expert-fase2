// Wrapper combinacional para verificação isolada da ALU do RVX.
// A lógica abaixo foi extraída do bloco da ALU existente em rtl/rvx_core.v.

module alu_wrapper (
    input  logic [31:0] rs1_data,
    input  logic [31:0] rs2_data,
    input  logic [31:0] immediate,
    input  logic        alu_2nd_operand_source,
    input  logic [3:0]  alu_operation_code,
    output logic [31:0] alu_output
);

    localparam logic [2:0] FUNCT3_ADD  = 3'b000;
    localparam logic [2:0] FUNCT3_SLL  = 3'b001;
    localparam logic [2:0] FUNCT3_SLT  = 3'b010;
    localparam logic [2:0] FUNCT3_SLTU = 3'b011;
    localparam logic [2:0] FUNCT3_XOR  = 3'b100;
    localparam logic [2:0] FUNCT3_SRL  = 3'b101;
    localparam logic [2:0] FUNCT3_OR   = 3'b110;
    localparam logic [2:0] FUNCT3_AND  = 3'b111;

    logic [31:0] alu_2nd_operand;
    logic [31:0] alu_minus_2nd_operand;
    logic [31:0] alu_adder_2nd_operand_mux;
    logic [31:0] alu_sra_result;
    logic [31:0] alu_srl_result;
    logic [31:0] alu_shift_right_mux;
    logic        alu_sltu_result;
    logic        alu_slt_result;

    assign alu_2nd_operand =
        alu_2nd_operand_source ? rs2_data : immediate;

    assign alu_minus_2nd_operand =
        -alu_2nd_operand;

    // O bit 3 seleciona ADD/SUB.
    assign alu_adder_2nd_operand_mux =
        alu_operation_code[3] ?
        alu_minus_2nd_operand :
        alu_2nd_operand;

    assign alu_sra_result =
        $signed(rs1_data) >>> alu_2nd_operand[4:0];

    assign alu_srl_result =
        rs1_data >> alu_2nd_operand[4:0];

    // O bit 3 seleciona SRL/SRA.
    assign alu_shift_right_mux =
        alu_operation_code[3] ?
        alu_sra_result :
        alu_srl_result;

    assign alu_sltu_result =
        rs1_data < alu_2nd_operand;

    assign alu_slt_result =
        (rs1_data[31] ^ alu_2nd_operand[31]) ?
        rs1_data[31] :
        alu_sltu_result;

    always_comb begin
        alu_output = 32'b0;

        case (alu_operation_code[2:0])
            FUNCT3_ADD:
                alu_output = rs1_data + alu_adder_2nd_operand_mux;

            FUNCT3_SRL:
                alu_output = alu_shift_right_mux;

            FUNCT3_OR:
                alu_output = rs1_data | alu_2nd_operand;

            FUNCT3_AND:
                alu_output = rs1_data & alu_2nd_operand;

            FUNCT3_XOR:
                alu_output = rs1_data ^ alu_2nd_operand;

            FUNCT3_SLT:
                alu_output = {31'b0, alu_slt_result};

            FUNCT3_SLTU:
                alu_output = {31'b0, alu_sltu_result};

            FUNCT3_SLL:
                alu_output =
                    rs1_data << alu_2nd_operand[4:0];

            default:
                alu_output = 32'b0;
        endcase
    end

endmodule