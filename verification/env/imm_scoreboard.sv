class imm_scoreboard extends uvm_subscriber #(imm_item);

    `uvm_component_utils(imm_scoreboard)

    int total = 0;
    int passed = 0;
    int failed = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void write(imm_item t);

        logic [31:0] expected;

        expected = imm_ref_pkg::predict(
            t.instruction,
            t.immediate_type
        );

        total++;

        if (t.immediate_output === expected) begin
            passed++;
            `uvm_info("IMM_SCOREBOARD",
                $sformatf("PASS | EXPECTED=%h ACTUAL=%h",
                    expected, t.immediate_output),
                UVM_HIGH)
        end
        else begin
            failed++;
            `uvm_error("IMM_SCOREBOARD",
                $sformatf("FAIL | EXPECTED=%h ACTUAL=%h",
                    expected, t.immediate_output))
        end

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("IMM_SCOREBOARD",
            $sformatf("TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                total, passed, failed),
            UVM_NONE)

        if (total == 0)
            `uvm_error("IMM_SCOREBOARD", "No transactions received")

    endfunction

endclass
