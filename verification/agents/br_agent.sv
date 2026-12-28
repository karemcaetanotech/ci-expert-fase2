class br_agent extends uvm_agent;

    `uvm_component_utils(br_agent)

    br_driver driver;
    br_sequencer sequencer;
    br_monitor monitor;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        monitor = br_monitor::type_id::create(
            "monitor", this);

        if (get_is_active() == UVM_ACTIVE) begin

            driver = br_driver::type_id::create(
                "driver", this);

            sequencer = br_sequencer::type_id::create(
                "sequencer", this);

        end

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(
                sequencer.seq_item_export);

    endfunction

endclass
