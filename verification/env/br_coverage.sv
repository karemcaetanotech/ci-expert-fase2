class br_coverage extends uvm_subscriber #(br_item);

    `uvm_component_utils(br_coverage)

    bit [3:0] category;
    logic taken;
    bit [1:0] sign_pair;
    bit [1:0] operand_order;

    covergroup br_cg;

        option.per_instance = 1;

        cp_category: coverpoint category {
            bins branch_ops[] = {[0:5]};
            bins illegal_branches[] = {[6:7]};
            bins jal = {8};
            bins jalr = {9};
            bins illegal_jalr = {10};
            bins other = {11};
        }

        cp_branch_op: coverpoint category
            iff (category < 6) {
            bins operations[] = {[0:5]};
        }

        cp_taken: coverpoint taken
            iff (category < 6) {
            bins not_taken = {0};
            bins branch_taken = {1};
        }

        cp_sign_pair: coverpoint sign_pair
            iff (category < 6) {
            bins combinations[] = {[0:3]};
        }

        cp_operand_order: coverpoint operand_order
            iff (category < 6) {
            bins equal = {0};
            bins less = {1};
            bins greater = {2};
        }

        cross_decision:
            cross cp_branch_op, cp_taken;

        cross_sign:
            cross cp_branch_op, cp_sign_pair;

        cross_order:
            cross cp_branch_op, cp_operand_order;

    endgroup

    function new(string name, uvm_component parent);

        super.new(name, parent);
        br_cg = new();

    endfunction

    function void write(br_item t);

        category = 11;

        case (t.instruction[6:0])

            7'h63: begin
                case (t.instruction[14:12])
                    0: category = 0;
                    1: category = 1;
                    4: category = 2;
                    5: category = 3;
                    6: category = 4;
                    7: category = 5;
                    2: category = 6;
                    3: category = 7;
                endcase
            end

            7'h6f:
                category = 8;

            7'h67:
                category = (t.instruction[14:12] == 0) ? 9 : 10;

            default:
                category = 11;

        endcase

        taken = t.take_branch;

        sign_pair = {t.rs1_data[31], t.rs2_data[31]};

        if (t.rs1_data == t.rs2_data)
            operand_order = 0;
        else if (t.rs1_data < t.rs2_data)
            operand_order = 1;
        else
            operand_order = 2;

        br_cg.sample();

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("BR_COVERAGE",
            $sformatf("Functional coverage: %0.2f%%",
                br_cg.get_inst_coverage()),
            UVM_NONE)

    endfunction

endclass
