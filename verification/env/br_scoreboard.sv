class br_scoreboard extends uvm_subscriber #(br_item);

    `uvm_component_utils(br_scoreboard)

    int total = 0;
    int passed = 0;
    int failed = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void write(br_item t);

        br_ref_pkg::br_expected_t expected;
        bit condition_ok;

        expected = br_ref_pkg::predict(
            t.instruction,
            t.rs1_data,
            t.rs2_data
        );

        condition_ok = 1;

        if (t.instruction[6:0] == 7'h63)
            condition_ok =
                (t.condition_satisfied ===
                 expected.condition_satisfied);

        total++;

        if (
            t.is_branch === expected.is_branch &&
            t.is_jump === expected.is_jump &&
            t.take_branch === expected.take_branch &&
            condition_ok
        ) begin

            passed++;

        end else begin

            failed++;

            `uvm_error("BR_SCOREBOARD",
                $sformatf(
                    "FAIL | INSTR=%h A=%h B=%h TAKE EXP=%b ACT=%b BRANCH EXP=%b ACT=%b JUMP EXP=%b ACT=%b CONDITION_OK=%b",
                    t.instruction,
                    t.rs1_data,
                    t.rs2_data,
                    expected.take_branch,
                    t.take_branch,
                    expected.is_branch,
                    t.is_branch,
                    expected.is_jump,
                    t.is_jump,
                    condition_ok
                ))

        end

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("BR_SCOREBOARD",
            $sformatf(
                "TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                total, passed, failed
            ),
            UVM_NONE)

        if (total == 0)
            `uvm_error("BR_SCOREBOARD",
                       "No transactions received")

    endfunction

endclass
