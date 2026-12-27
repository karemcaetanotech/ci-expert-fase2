class dec_scoreboard extends uvm_subscriber #(dec_item);

    `uvm_component_utils(dec_scoreboard)

    int total = 0;
    int passed = 0;
    int failed = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void write(dec_item t);

        dec_ref_pkg::dec_expected_t expected;

        bit registers_ok;
        bit alu_ok;

        expected = dec_ref_pkg::predict(t.instruction);

        registers_ok = 1;
        alu_ok = 1;

        if (expected.class_flags == 11'h001 &&
            expected.illegal_instruction == 1'b0) begin

            if ($test$plusargs("CHECK_REGISTERS")) begin

                registers_ok =
                    (t.rd_address === t.instruction[11:7]) &&
                    (t.rs1_address === t.instruction[19:15]) &&
                    (t.rs2_address === t.instruction[24:20]);

            end

            if ($test$plusargs("CHECK_ALU_CONTROL")) begin

                alu_ok =
                    (t.alu_operation ===
                    {t.instruction[30], t.instruction[14:12]});

            end

        end

        total++;

        if (
            t.class_flags === expected.class_flags &&
            t.immediate_type === expected.immediate_type &&
            t.illegal_instruction === expected.illegal_instruction &&
            registers_ok &&
            alu_ok
        ) begin

            passed++;

        end
        else begin

            failed++;

            `uvm_error("DEC_SCOREBOARD",
                $sformatf(
                    "FAIL | INSTR=%h CLASS EXP=%h ACT=%h FORMAT EXP=%d ACT=%d ILLEGAL EXP=%b ACT=%b REG_OK=%b ALU_OK=%b",
                    t.instruction,
                    expected.class_flags, t.class_flags,
                    expected.immediate_type, t.immediate_type,
                    expected.illegal_instruction,
                    t.illegal_instruction,
                    registers_ok,
                    alu_ok
                ))

        end

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info("DEC_SCOREBOARD",
            $sformatf("TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                total, passed, failed),
            UVM_NONE)

        if (total == 0)
            `uvm_error("DEC_SCOREBOARD", "No transactions received")

    endfunction

endclass
