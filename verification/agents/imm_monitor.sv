class imm_monitor extends uvm_monitor;

    `uvm_component_utils(imm_monitor)

    virtual imm_if vif;

    uvm_analysis_port #(imm_item) analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual imm_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("IMM_MONITOR", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        imm_item item;

        forever begin

            @(posedge vif.clk);

            if (vif.valid === 1'b1) begin

                item = imm_item::type_id::create("observed_item");

                item.instruction = vif.instruction;
                item.immediate_type = vif.immediate_type;
                item.immediate_output = vif.immediate_output;

                analysis_port.write(item);

            end

        end

    endtask

endclass
