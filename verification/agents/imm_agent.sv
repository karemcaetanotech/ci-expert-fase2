class imm_agent extends uvm_agent;

    `uvm_component_utils(imm_agent)

    imm_driver driver;
    imm_monitor monitor;
    imm_sequencer sequencer;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        driver = imm_driver::type_id::create("driver", this);
        monitor = imm_monitor::type_id::create("monitor", this);
        sequencer = imm_sequencer::type_id::create("sequencer", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        driver.seq_item_port.connect(sequencer.seq_item_export);

    endfunction

endclass
