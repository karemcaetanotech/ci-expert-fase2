module dec_rtl_smoke_tb;

    logic [31:0] stimulus_instruction;
    wire [10:0] class_flags;

    int total = 0;
    int passed = 0;
    int failed = 0;

    rvx_core dut (
        .clock(1'b0),
        .reset(1'b1),
        .halt(1'b1),
        .read_data(32'b0),
        .read_response(1'b0),
        .write_response(1'b0),
        .irq_external(1'b0),
        .irq_timer(1'b0),
        .irq_software(1'b0),
        .irq_fast(16'b0),
        .real_time_clock(64'b0)
    );

    assign class_flags = {
        dut.system_type,
        dut.misc_mem_type,
        dut.auipc_type,
        dut.lui_type,
        dut.jalr_type,
        dut.jal_type,
        dut.branch_type,
        dut.store_type,
        dut.load_type,
        dut.op_imm_type,
        dut.op_type
    };

    task check(
        input string name,
        input logic [31:0] word,
        input logic [10:0] expected_class,
        input logic [2:0] expected_format,
        input logic expected_illegal
    );

        stimulus_instruction = word;

        force dut.instruction = stimulus_instruction;

        #1;

        total++;

        if (
            class_flags === expected_class &&
            dut.immediate_type === expected_format &&
            dut.illegal_instruction === expected_illegal
        ) begin

            passed++;

            $display("PASS | %s | CLASS=%h FORMAT=%d ILLEGAL=%b",
                name, class_flags, dut.immediate_type,
                dut.illegal_instruction);

        end
        else begin

            failed++;

            $display(
                "FAIL | %s | CLASS EXP=%h ACT=%h FORMAT EXP=%d ACT=%d ILLEGAL EXP=%b ACT=%b",
                name,
                expected_class, class_flags,
                expected_format, dut.immediate_type,
                expected_illegal, dut.illegal_instruction
            );

        end

    endtask

    initial begin

        check("ADD",   32'h002081B3, 11'h001, 1, 0);
        check("ADDI",  32'h00108193, 11'h002, 1, 0);

        check("LW",    32'h0000A183, 11'h004, 1, 0);
        check("SW",    32'h0020A023, 11'h008, 2, 0);

        check("BEQ",   32'h00208063, 11'h010, 3, 0);

        check("JAL",   32'h000000EF, 11'h020, 5, 0);
        check("JALR",  32'h000080E7, 11'h040, 1, 0);

        check("LUI",   32'h000001B7, 11'h080, 4, 0);
        check("AUIPC", 32'h00000197, 11'h100, 4, 0);

        check("FENCE", 32'h0FF0000F, 11'h200, 1, 0);

        check("ECALL", 32'h00000073, 11'h400, 1, 0);
        check("CSRRW", 32'h340091F3, 11'h400, 6, 0);

        check("UNKNOWN", 32'h00000000, 11'h000, 1, 1);


        // Negative instruction decoding tests

        check("ILLEGAL_STORE",  32'h00003023, 11'h008, 2, 1);
        check("ILLEGAL_LOAD",   32'h00003003, 11'h004, 1, 1);
        check("ILLEGAL_JALR",   32'h00001067, 11'h040, 1, 1);
        check("ILLEGAL_BRANCH", 32'h00002063, 11'h010, 3, 1);
        check("ILLEGAL_OP",     32'h02000033, 11'h001, 1, 1);
        check("ILLEGAL_OP_IMM", 32'h02001013, 11'h002, 1, 1);
        check("ILLEGAL_SYSTEM", 32'h00200073, 11'h400, 1, 1);
        check("ILLEGAL_MISC",   32'h0000100F, 11'h200, 1, 1);

        release dut.instruction;

        $display("==============================");
        $display("INSTRUCTION DECODER RESULTS");
        $display("TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                 total, passed, failed);
        $display("==============================");

        if (failed != 0)
            $fatal(1, "Decoder verification failed");

        $finish;

    end

endmodule
