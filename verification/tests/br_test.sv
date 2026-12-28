class br_test extends uvm_test;

    `uvm_component_utils(br_test)

    br_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = br_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);

        br_sequence seq;

        phase.raise_objection(this);

        seq = br_sequence::type_id::create("seq");

        void'($value$plusargs("NUM_VECTORS=%d", seq.num_vectors));

        seq.directed = !$test$plusargs("RANDOM_ONLY");
        seq.balanced = $test$plusargs("BALANCED_RANDOM");

        seq.start(env.agent.sequencer);

        phase.drop_objection(this);

    endtask

endclass
