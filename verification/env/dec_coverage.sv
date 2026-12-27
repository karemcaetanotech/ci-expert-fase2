class dec_coverage extends uvm_subscriber #(dec_item);

    `uvm_component_utils(dec_coverage)

    int unsigned class_id;
    bit illegal;
    bit [2:0] fmt;
    bit [2:0] funct3;
    int unsigned system_kind;
    int unsigned arith_kind;

    covergroup dec_cg;

        option.per_instance = 1;

        cp_class: coverpoint class_id {
            bins classes[] = {[0:11]};
        }

        cp_legality: coverpoint illegal {
            bins legal = {0};
            bins invalid = {1};
        }

        class_legality: cross cp_class, cp_legality {

            ignore_bins no_invalid =
                binsof(cp_class) intersect {5,7,8}
                && binsof(cp_legality.invalid);

            ignore_bins no_valid =
                binsof(cp_class) intersect {11}
                && binsof(cp_legality.legal);
        }

        cp_format: coverpoint fmt {
            bins formats[] = {[1:6]};
        }

        cp_op_funct3: coverpoint funct3
            iff (class_id == 0 && !illegal) {
            bins operations[] = {[0:7]};
        }

        cp_opimm_funct3: coverpoint funct3
            iff (class_id == 1 && !illegal) {
            bins operations[] = {[0:7]};
        }

        cp_system: coverpoint system_kind
            iff (class_id == 10) {
            bins cases[] = {[0:4]};
        }

        cp_arithmetic: coverpoint arith_kind
            iff (class_id inside {0,1} && !illegal) {
            bins normal = {0};
            bins sub = {1};
            bins sra = {2};
            bins srai = {3};
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        dec_cg = new();
    endfunction

    function void write(dec_item t);

        dec_ref_pkg::dec_expected_t e;

        e = dec_ref_pkg::predict(t.instruction);

        illegal = e.illegal_instruction;
        fmt = e.immediate_type;
        funct3 = t.instruction[14:12];

        case (e.class_flags)
            11'h001: class_id = 0;
            11'h002: class_id = 1;
            11'h004: class_id = 2;
            11'h008: class_id = 3;
            11'h010: class_id = 4;
            11'h020: class_id = 5;
            11'h040: class_id = 6;
            11'h080: class_id = 7;
            11'h100: class_id = 8;
            11'h200: class_id = 9;
            11'h400: class_id = 10;
            default: class_id = 11;
        endcase

        case (t.instruction)
            32'h00000073: system_kind = 0;
            32'h00100073: system_kind = 1;
            32'h30200073: system_kind = 2;
            default: system_kind = (fmt == 6) ? 3 : 4;
        endcase

        arith_kind = 0;

        if (t.instruction[31:25] == 7'h20) begin

            if (class_id == 0 && funct3 == 0)
                arith_kind = 1;
            else if (class_id == 0 && funct3 == 5)
                arith_kind = 2;
            else if (class_id == 1 && funct3 == 5)
                arith_kind = 3;

        end

        dec_cg.sample();

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("DEC_COVERAGE",
            $sformatf("Functional coverage: %0.2f%%",
                dec_cg.get_inst_coverage()),
            UVM_NONE)

    endfunction

endclass
