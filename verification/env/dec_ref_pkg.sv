package dec_ref_pkg;

    typedef struct packed {
        logic [10:0] class_flags;
        logic [2:0] immediate_type;
        logic illegal_instruction;
    } dec_expected_t;

    function automatic dec_expected_t predict(
        input logic [31:0] word
    );

        dec_expected_t e;

        logic [6:0] opcode;
        logic [6:0] funct7;
        logic [2:0] funct3;

        opcode = word[6:0];
        funct3 = word[14:12];
        funct7 = word[31:25];

        e.class_flags = 0;
        e.immediate_type = 1;
        e.illegal_instruction = 0;

        case (opcode)

            7'h33: begin
                e.class_flags = 11'h001;

                e.illegal_instruction =
                    !(funct7 == 0 ||
                     (funct7 == 7'h20 &&
                      funct3 inside {0,5}));
            end

            7'h13: begin
                e.class_flags = 11'h002;

                if (funct3 == 1)
                    e.illegal_instruction = (funct7 != 0);
                else if (funct3 == 5)
                    e.illegal_instruction =
                        !(funct7 inside {0,7'h20});
            end

            7'h03: begin
                e.class_flags = 11'h004;
                e.illegal_instruction =
                    !(funct3 inside {0,1,2,4,5});
            end

            7'h23: begin
                e.class_flags = 11'h008;
                e.immediate_type = 2;
                e.illegal_instruction =
                    !(funct3 inside {0,1,2});
            end

            7'h63: begin
                e.class_flags = 11'h010;
                e.immediate_type = 3;
                e.illegal_instruction =
                    !(funct3 inside {0,1,4,5,6,7});
            end

            7'h6F: begin
                e.class_flags = 11'h020;
                e.immediate_type = 5;
            end

            7'h67: begin
                e.class_flags = 11'h040;
                e.illegal_instruction = (funct3 != 0);
            end

            7'h37: begin
                e.class_flags = 11'h080;
                e.immediate_type = 4;
            end

            7'h17: begin
                e.class_flags = 11'h100;
                e.immediate_type = 4;
            end

            7'h0F: begin
                e.class_flags = 11'h200;
                e.illegal_instruction = (funct3 != 0);
            end

            7'h73: begin
                e.class_flags = 11'h400;

                if (funct3 inside {1,2,3,5,6,7})
                    e.immediate_type = 6;
                else
                    e.illegal_instruction =
                        !(word inside {
                            32'h00000073,
                            32'h00100073,
                            32'h30200073
                        });
            end

            default:
                e.illegal_instruction = 1;

        endcase

        return e;

    endfunction

endpackage
