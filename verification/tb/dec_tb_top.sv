module dec_tb_top;

    import uvm_pkg::*;
    import dec_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;

    dec_if vif(clk);

    logic [31:0] stimulus_instruction;

    rvx_core dut (
        .clock(1'b0),
        .reset(1'b1),
        .halt(1'b1),
        .rw_address(),
        .read_data(32'b0),
        .read_request(),
        .read_response(1'b0),
        .write_data(),
        .write_strobe(),
        .write_request(),
        .write_response(1'b0),
        .irq_external(1'b0),
        .irq_external_response(),
        .irq_timer(1'b0),
        .irq_timer_response(),
        .irq_software(1'b0),
        .irq_software_response(),
        .irq_fast(16'b0),
        .irq_fast_response(),
        .real_time_clock(64'b0)
    );

    always @(vif.instruction) begin

        stimulus_instruction = vif.instruction;

        force dut.instruction = stimulus_instruction;

    end

    assign vif.class_flags = {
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

    assign vif.immediate_type = dut.immediate_type;

    assign vif.illegal_instruction = dut.illegal_instruction;

    assign vif.rd_address = dut.instruction_rd_address;
    assign vif.rs1_address = dut.instruction_rs1_address;
    assign vif.rs2_address = dut.instruction_rs2_address;
    assign vif.alu_operation = dut.alu_operation_code;


    initial begin

        uvm_config_db#(virtual dec_if)::set(
            null, "*", "vif", vif
        );

        run_test("dec_test");

    end


    // Instruction input fault injection

    int fault_bit;
    logic [31:0] original_instruction;
    logic [31:0] faulty_instruction;

    initial begin

        if ($value$plusargs("INSTR_FAULT_BIT=%d", fault_bit)) begin

            if (fault_bit < 0 || fault_bit > 31)
                $fatal(1, "Invalid fault bit");

            @(posedge vif.valid);

            #1;

            original_instruction = dut.instruction;

            faulty_instruction =
                original_instruction ^ (32'h1 << fault_bit);

            force dut.instruction = faulty_instruction;

            $display(
                "[FAULT_INJECTION] BIT=%0d ORIGINAL=%h FAULTY=%h",
                fault_bit,
                original_instruction,
                faulty_instruction
            );

            @(negedge vif.valid);

            force dut.instruction = stimulus_instruction;

            $display("[FAULT_INJECTION] Instruction restored");

        end

    end

endmodule
