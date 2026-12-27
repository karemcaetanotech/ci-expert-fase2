module imm_tb_top;

    import uvm_pkg::*;
    import imm_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;

    imm_if vif(clk);

    logic [31:0] stimulus_instruction;
    logic [2:0] stimulus_type;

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

    always @(vif.instruction or vif.immediate_type) begin

        stimulus_instruction = vif.instruction;
        stimulus_type = vif.immediate_type;

        force dut.instruction = stimulus_instruction;
        force dut.immediate_type = stimulus_type;

    end

    assign vif.immediate_output = dut.immediate;

    initial begin

        uvm_config_db#(virtual imm_if)::set(
            null, "*", "vif", vif
        );

        run_test("imm_test");

    end


    // Controlled single-bit fault injection

    int fault_bit;
    logic [31:0] original_immediate;
    logic [31:0] faulty_immediate;

    initial begin

        if ($value$plusargs("FAULT_BIT=%d", fault_bit)) begin

            if (fault_bit < 0 || fault_bit > 31)
                $fatal(1, "Invalid fault bit");

            @(posedge vif.valid);

            #1;

            if (vif.immediate_type !== 3'd1)
                $fatal(1, "Expected I-Type transaction");

            original_immediate = dut.immediate_i_type;

            faulty_immediate =
                original_immediate ^ (32'h1 << fault_bit);

            force dut.immediate_i_type = faulty_immediate;

            $display(
                "[FAULT_INJECTION] BIT=%0d ORIGINAL=%h FAULTY=%h",
                fault_bit,
                original_immediate,
                faulty_immediate
            );

            @(negedge vif.valid);

            release dut.immediate_i_type;

            $display("[FAULT_INJECTION] Fault released");

        end

    end

endmodule
