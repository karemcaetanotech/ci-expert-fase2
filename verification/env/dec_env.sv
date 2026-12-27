class dec_env extends uvm_env;

    `uvm_component_utils(dec_env)

    dec_agent agent;
    dec_scoreboard scoreboard;
    dec_coverage coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agent = dec_agent::type_id::create("agent", this);
        scoreboard = dec_scoreboard::type_id::create("scoreboard", this);
        coverage = dec_coverage::type_id::create("coverage", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        agent.monitor.analysis_port.connect(scoreboard.analysis_export);
        agent.monitor.analysis_port.connect(coverage.analysis_export);

    endfunction

endclass
