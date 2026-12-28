module br_tb_top;

    import uvm_pkg::*;
    import br_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;

    br_if vif(clk);

    wire [31:0] stimulus_instruction;
    wire [31:0] operand_a;
    wire [31:0] operand_b;

    assign stimulus_instruction = vif.instruction;
    assign operand_a = vif.rs1_data;
    assign operand_b = vif.rs2_data;

    rvx_core dut(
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

    assign vif.is_branch = dut.is_branch;
    assign vif.is_jump = dut.is_jump;
    assign vif.condition_satisfied = dut.branch_condition_satisfied;
    assign vif.take_branch = dut.take_branch;

    initial begin

        force dut.instruction = stimulus_instruction;
        force dut.rs1_data = operand_a;
        force dut.rs2_data = operand_b;

        uvm_config_db#(virtual br_if)::set(
            null, "*", "vif", vif);

        run_test();

    end


    logic [31:0] faulty_operand;

    int fault_bit;
    int fault_txn;

    initial begin

        if ($value$plusargs("RS1_FAULT_BIT=%d", fault_bit)) begin

            if (!$value$plusargs("FAULT_TXN=%d", fault_txn))
                fault_txn = 0;

            if (fault_bit < 0 || fault_bit > 31 ||
                fault_txn < 0 || fault_txn > 66)
                $fatal(1, "Invalid fault parameters");

            for (int i = 0; i <= fault_txn; i++)
                @(posedge vif.valid);

            #1;

            faulty_operand = operand_a ^
                             (32'h00000001 << fault_bit);

            force dut.rs1_data = faulty_operand;

            #1;

            $display(
                "[FAULT_INJECTION] TXN=%0d BIT=%0d INSTR=%h ORIGINAL=%h FAULTY=%h OBSERVED=%h RS2=%h",
                fault_txn, fault_bit,
                stimulus_instruction,
                operand_a, faulty_operand,
                dut.rs1_data, operand_b
            );

            @(negedge vif.valid);

            force dut.rs1_data = operand_a;

            #1;

            $display(
                "[FAULT_INJECTION] Operand restored: %h",
                dut.rs1_data
            );

        end

    end

endmodule
