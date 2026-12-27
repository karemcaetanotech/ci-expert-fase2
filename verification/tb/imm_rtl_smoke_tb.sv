
module imm_rtl_smoke_tb;

    logic [31:0] stimulus_instruction;
    logic [2:0] stimulus_type;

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

    task check(
        input string name,
        input logic [2:0] fmt,
        input logic [31:0] word,
        input logic [31:0] expected
    );

        stimulus_instruction = word;
        stimulus_type = fmt;

        force dut.instruction = stimulus_instruction;
        force dut.immediate_type = stimulus_type;

        #1;

        total++;

        if (dut.immediate === expected) begin
            passed++;
            $display("PASS | %s | RESULT=%h",
                     name, dut.immediate);
        end
        else begin
            failed++;
            $display("FAIL | %s | EXPECTED=%h ACTUAL=%h",
                     name, expected, dut.immediate);
        end

    endtask

    initial begin

        // I-Type
        check("I_MAX", 1, 32'h7FF00000, 32'h000007FF);
        check("I_MIN", 1, 32'h80000000, 32'hFFFFF800);
        check("I_NEG", 1, 32'hFFF00000, 32'hFFFFFFFF);

        // S-Type
        check("S_MAX", 2, 32'h7E000F80, 32'h000007FF);
        check("S_MIN", 2, 32'h80000000, 32'hFFFFF800);
        check("S_NEG", 2, 32'hFE000F80, 32'hFFFFFFFF);

        // B-Type
        check("B_MAX", 3, 32'h7E000F80, 32'h00000FFE);
        check("B_MIN", 3, 32'h80000000, 32'hFFFFF000);
        check("B_NEG", 3, 32'hFE000F80, 32'hFFFFFFFE);

        // U-Type
        check("U_ZERO", 4, 32'h00000FFF, 32'h00000000);
        check("U_MSB",  4, 32'h80000000, 32'h80000000);
        check("U_MAX",  4, 32'hFFFFFFFF, 32'hFFFFF000);

        // J-Type
        check("J_MAX", 5, 32'h7FFFF000, 32'h000FFFFE);
        check("J_MIN", 5, 32'h80000000, 32'hFFF00000);
        check("J_NEG", 5, 32'hFFFFF000, 32'hFFFFFFFE);

        // CSR-Type
        check("CSR_ZERO", 6, 32'h80000000, 32'h00000000);
        check("CSR_MAX",  6, 32'hFFFFFFFF, 32'h0000001F);

        // Default selector
        check("DEFAULT_0", 0, 32'hFFF00000, 32'hFFFFFFFF);
        check("DEFAULT_7", 7, 32'h7FF00000, 32'h000007FF);

        release dut.instruction;
        release dut.immediate_type;

        $display("==============================");
        $display("IMMEDIATE GENERATOR RTL RESULTS");
        $display("TOTAL=%0d | PASSED=%0d | FAILED=%0d",
                  total, passed, failed);
        $display("==============================");

        if (failed != 0)
            $fatal(1, "Immediate Generator verification failed");

        $finish;

    end

endmodule
