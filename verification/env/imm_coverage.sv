class imm_coverage extends uvm_subscriber #(imm_item);

    `uvm_component_utils(imm_coverage)

    logic [2:0] fmt;
    logic [31:0] expected;
    int unsigned category;

    covergroup imm_cg;

        option.per_instance = 1;

        cp_format: coverpoint fmt {
            bins selectors[] = {[0:7]};
        }

        cp_i: coverpoint category iff (fmt == 1) {
            bins cases[] = {[0:4]};
        }

        cp_s: coverpoint category iff (fmt == 2) {
            bins cases[] = {[0:4]};
        }

        cp_b: coverpoint category iff (fmt == 3) {
            bins cases[] = {[0:4]};
        }

        cp_u: coverpoint category iff (fmt == 4) {
            bins cases[] = {[0:3]};
        }

        cp_j: coverpoint category iff (fmt == 5) {
            bins cases[] = {[0:4]};
        }

        cp_csr: coverpoint category iff (fmt == 6) {
            bins cases[] = {[0:2]};
        }

        cp_default_sign: coverpoint expected[31]
            iff (fmt inside {0,7}) {
            bins nonnegative = {0};
            bins negative = {1};
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        imm_cg = new();
    endfunction

    function void write(imm_item t);

        logic [31:0] min_value;
        logic [31:0] max_value;

        fmt = t.immediate_type;

        expected = imm_ref_pkg::predict(
            t.instruction, fmt
        );

        category = 0;

        case (fmt)

            1, 2: begin
                min_value = 32'hFFFFF800;
                max_value = 32'h000007FF;
            end

            3: begin
                min_value = 32'hFFFFF000;
                max_value = 32'h00000FFE;
            end

            5: begin
                min_value = 32'hFFF00000;
                max_value = 32'h000FFFFE;
            end

            default: begin
                min_value = 0;
                max_value = 0;
            end

        endcase

        if (fmt inside {1,2,3,5}) begin

            if (expected == 0)
                category = 0;
            else if (expected == min_value)
                category = 1;
            else if (expected == max_value)
                category = 2;
            else if (expected[31])
                category = 3;
            else
                category = 4;

        end
        else if (fmt == 4) begin

            if (expected == 0)
                category = 0;
            else if (expected == 32'h80000000)
                category = 1;
            else if (expected == 32'hFFFFF000)
                category = 2;
            else
                category = 3;

        end
        else if (fmt == 6) begin

            if (expected == 0)
                category = 0;
            else if (expected == 31)
                category = 1;
            else
                category = 2;

        end

        imm_cg.sample();

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("IMM_COVERAGE",
            $sformatf("Functional coverage: %0.2f%%",
                imm_cg.get_inst_coverage()),
            UVM_NONE)

    endfunction

endclass
