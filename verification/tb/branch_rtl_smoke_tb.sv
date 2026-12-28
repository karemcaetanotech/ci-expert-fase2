module branch_rtl_smoke_tb;

    logic [31:0] stimulus_instruction;
    logic [31:0] operand_a;
    logic [31:0] operand_b;

    int total = 0;
    int passed = 0;
    int failed = 0;

    rvx_core dut(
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

    function automatic logic [31:0] branch_instr(
        input logic [2:0] funct3
    );
        return {7'b0, 5'd2, 5'd1, funct3, 5'b0, 7'h63};
    endfunction

    task automatic check_case(
        input string name,
        input logic [31:0] instruction,
        input logic [31:0] a,
        input logic [31:0] b,
        input logic expected_branch,
        input logic expected_jump,
        input logic expected_take
    );

        stimulus_instruction = instruction;
        operand_a = a;
        operand_b = b;

        #1;

        total++;

        if (
            dut.is_branch === expected_branch &&
            dut.is_jump === expected_jump &&
            dut.take_branch === expected_take &&
            (!expected_branch ||
             dut.branch_condition_satisfied === expected_take)
        ) begin

            passed++;

            $display("PASS | %s | BRANCH=%b JUMP=%b TAKE=%b",
                name, dut.is_branch,
                dut.is_jump, dut.take_branch);

        end else begin

            failed++;

            $display("FAIL | %s | EXPECTED=%b ACTUAL=%b",
                name, expected_take, dut.take_branch);

        end

    endtask

    initial begin

        force dut.instruction = stimulus_instruction;
        force dut.rs1_data = operand_a;
        force dut.rs2_data = operand_b;

        // BEQ
        check_case("BEQ_ZERO", branch_instr(0), 0, 0, 1, 0, 1);
        check_case("BEQ_DIFF", branch_instr(0), 0, 1, 1, 0, 0);
        check_case("BEQ_MAX", branch_instr(0), '1, '1, 1, 0, 1);
        check_case("BEQ_LIMIT", branch_instr(0),
                   32'h80000000, 32'h7fffffff, 1, 0, 0);

        // BNE
        check_case("BNE_ZERO", branch_instr(1), 0, 0, 1, 0, 0);
        check_case("BNE_DIFF", branch_instr(1), 0, 1, 1, 0, 1);
        check_case("BNE_MAX", branch_instr(1), '1, '1, 1, 0, 0);
        check_case("BNE_LIMIT", branch_instr(1),
                   32'h80000000, 32'h7fffffff, 1, 0, 1);

        // BLT signed
        check_case("BLT_NEG", branch_instr(4), '1, 0, 1, 0, 1);
        check_case("BLT_POS", branch_instr(4), 0, '1, 1, 0, 0);
        check_case("BLT_EQUAL", branch_instr(4), 5, 5, 1, 0, 0);
        check_case("BLT_LIMIT", branch_instr(4),
                   32'h80000000, 32'h7fffffff, 1, 0, 1);

        // BGE signed
        check_case("BGE_NEG", branch_instr(5), '1, 0, 1, 0, 0);
        check_case("BGE_POS", branch_instr(5), 0, '1, 1, 0, 1);
        check_case("BGE_EQUAL", branch_instr(5), 5, 5, 1, 0, 1);
        check_case("BGE_LIMIT", branch_instr(5),
                   32'h80000000, 32'h7fffffff, 1, 0, 0);

        // BLTU unsigned
        check_case("BLTU_MAX", branch_instr(6), '1, 0, 1, 0, 0);
        check_case("BLTU_ZERO", branch_instr(6), 0, '1, 1, 0, 1);
        check_case("BLTU_EQUAL", branch_instr(6), 5, 5, 1, 0, 0);
        check_case("BLTU_LIMIT", branch_instr(6),
                   32'h80000000, 32'h7fffffff, 1, 0, 0);

        // BGEU unsigned
        check_case("BGEU_MAX", branch_instr(7), '1, 0, 1, 0, 1);
        check_case("BGEU_ZERO", branch_instr(7), 0, '1, 1, 0, 0);
        check_case("BGEU_EQUAL", branch_instr(7), 5, 5, 1, 0, 1);
        check_case("BGEU_LIMIT", branch_instr(7),
                   32'h80000000, 32'h7fffffff, 1, 0, 1);

        // Illegal branches
        check_case("ILLEGAL_BRANCH_2",
                   branch_instr(2), 0, 0, 0, 0, 0);
        check_case("ILLEGAL_BRANCH_3",
                   branch_instr(3), 0, 0, 0, 0, 0);

        // Jumps and other instructions
        check_case("JAL", 32'h0000006f, 0, 0, 0, 1, 1);
        check_case("JALR", 32'h00008067, 0, 0, 0, 1, 1);
        check_case("ILLEGAL_JALR", 32'h00009067, 0, 0, 0, 0, 0);
        check_case("ADD", 32'h002081b3, 0, 0, 0, 0, 0);
        check_case("UNKNOWN", 32'hffffffff, 0, 0, 0, 0, 0);

        release dut.instruction;
        release dut.rs1_data;
        release dut.rs2_data;

        $display("==============================");
        $display("BRANCH DECISION RTL RESULTS");
        $display("TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                 total, passed, failed);
        $display("==============================");

        if (failed != 0)
            $fatal(1, "Branch verification failed");

        $finish;

    end

endmodule
