class imm_driver extends uvm_driver #(imm_item);

    `uvm_component_utils(imm_driver)

    virtual imm_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual imm_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("IMM_DRIVER", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        imm_item item;

        vif.valid = 0;
        vif.instruction = 0;
        vif.immediate_type = 0;

        forever begin

            seq_item_port.get_next_item(item);

            @(negedge vif.clk);

            vif.instruction = item.instruction;
            vif.immediate_type = item.immediate_type;
            vif.valid = 1;

            @(posedge vif.clk);
            @(negedge vif.clk);

            vif.valid = 0;

            seq_item_port.item_done();

        end

    endtask

endclass
