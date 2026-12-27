class dec_test extends uvm_test;

    `uvm_component_utils(dec_test)

    dec_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = dec_env::type_id::create("env", this);

    endfunction

    task run_phase(uvm_phase phase);

        dec_sequence seq;
        int expected_count;

        phase.raise_objection(this);

        seq = dec_sequence::type_id::create("seq");

        void'($value$plusargs("NUM_VECTORS=%d", seq.num_vectors));

        seq.directed = !$test$plusargs("RANDOM_ONLY");
        seq.balanced = $test$plusargs("BALANCED_RANDOM");

        if (seq.num_vectors < 0)
            `uvm_fatal("DEC_TEST", "Invalid number of vectors")

        expected_count = (seq.directed ? 42 : 0) + seq.num_vectors;

        if (expected_count == 0)
            `uvm_fatal("DEC_TEST", "No test vectors configured")

        seq.start(env.agent.sequencer);

        if (env.scoreboard.total != expected_count)
            `uvm_error("DEC_TEST", "Unexpected transaction count")

        phase.drop_objection(this);

    endtask

endclass
