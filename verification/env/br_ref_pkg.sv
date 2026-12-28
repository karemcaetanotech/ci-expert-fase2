package br_ref_pkg;

    typedef struct packed {
        bit is_branch;
        bit is_jump;
        bit condition_satisfied;
        bit take_branch;
    } br_expected_t;

    function automatic br_expected_t predict(
        input bit [31:0] instruction,
        input bit [31:0] a,
        input bit [31:0] b
    );

        br_expected_t result;
        bit [6:0] opcode;
        bit [2:0] funct3;

        opcode = instruction[6:0];
        funct3 = instruction[14:12];

        result = '0;

        case (opcode)

            7'h63: begin

                result.is_branch = 1;

                case (funct3)
                    3'b000:
                        result.condition_satisfied = (a == b);
                    3'b001:
                        result.condition_satisfied = (a != b);
                    3'b100:
                        result.condition_satisfied =
                            ($signed(a) < $signed(b));
                    3'b101:
                        result.condition_satisfied =
                            ($signed(a) >= $signed(b));
                    3'b110:
                        result.condition_satisfied = (a < b);
                    3'b111:
                        result.condition_satisfied = (a >= b);
                    default:
                        result.is_branch = 0;
                endcase

            end

            7'h6f:
                result.is_jump = 1;

            7'h67:
                result.is_jump = (funct3 == 0);

            default:
                result = '0;

        endcase

        result.take_branch =
            result.is_jump ||
            (result.is_branch && result.condition_satisfied);

        return result;

    endfunction

endpackage
