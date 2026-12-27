class dec_driver extends uvm_driver #(dec_item);

    `uvm_component_utils(dec_driver)

    virtual dec_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual dec_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("DEC_DRIVER", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        dec_item item;

        vif.valid = 0;
        vif.instruction = 0;

        forever begin

            seq_item_port.get_next_item(item);

            @(negedge vif.clk);

            vif.instruction = item.instruction;
            vif.valid = 1;

            @(posedge vif.clk);
            @(negedge vif.clk);

            vif.valid = 0;

            seq_item_port.item_done();

        end

    endtask

endclass
