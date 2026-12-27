class dec_agent extends uvm_agent;

    `uvm_component_utils(dec_agent)

    dec_driver driver;
    dec_monitor monitor;
    dec_sequencer sequencer;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        driver = dec_driver::type_id::create("driver", this);
        monitor = dec_monitor::type_id::create("monitor", this);
        sequencer = dec_sequencer::type_id::create("sequencer", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        driver.seq_item_port.connect(sequencer.seq_item_export);

    endfunction

endclass
