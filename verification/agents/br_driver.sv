class br_driver extends uvm_driver #(br_item);

    `uvm_component_utils(br_driver)

    virtual br_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual br_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("BR_DRIVER", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        br_item item;

        vif.valid = 0;

        forever begin

            seq_item_port.get_next_item(item);

            @(negedge vif.clk);

            vif.instruction = item.instruction;
            vif.rs1_data = item.rs1_data;
            vif.rs2_data = item.rs2_data;
            vif.valid = 1;

            @(negedge vif.clk);

            vif.valid = 0;

            seq_item_port.item_done();

        end

    endtask

endclass
