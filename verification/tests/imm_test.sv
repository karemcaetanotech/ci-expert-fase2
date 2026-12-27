class imm_test extends uvm_test;

    `uvm_component_utils(imm_test)

    imm_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = imm_env::type_id::create("env", this);

    endfunction

    task run_phase(uvm_phase phase);

        imm_sequence seq;
        int expected_count;

        phase.raise_objection(this);

        seq = imm_sequence::type_id::create("seq");

        void'($value$plusargs("NUM_VECTORS=%d", seq.num_vectors));

        seq.directed = !$test$plusargs("RANDOM_ONLY");

        if (seq.num_vectors < 0)
            `uvm_fatal("IMM_TEST", "Invalid number of vectors")

        expected_count = (seq.directed ? 29 : 0) + seq.num_vectors;

        if (expected_count == 0)
            `uvm_fatal("IMM_TEST", "No test vectors configured")

        seq.start(env.agent.sequencer);

        if (env.scoreboard.total != expected_count)
            `uvm_error("IMM_TEST", "Unexpected transaction count")

        phase.drop_objection(this);

    endtask

endclass
