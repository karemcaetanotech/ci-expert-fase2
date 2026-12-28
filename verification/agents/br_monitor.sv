class br_monitor extends uvm_monitor;

    `uvm_component_utils(br_monitor)

    virtual br_if vif;
    uvm_analysis_port #(br_item) analysis_port;

    function new(string name, uvm_component parent);

        super.new(name, parent);
        analysis_port = new("analysis_port", this);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual br_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("BR_MONITOR", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        br_item item;

        forever begin

            @(posedge vif.clk);

            if (vif.valid === 1'b1) begin

                item = br_item::type_id::create("observed_item");

                item.instruction = vif.instruction;
                item.rs1_data = vif.rs1_data;
                item.rs2_data = vif.rs2_data;

                item.is_branch = vif.is_branch;
                item.is_jump = vif.is_jump;
                item.condition_satisfied = vif.condition_satisfied;
                item.take_branch = vif.take_branch;

                analysis_port.write(item);

            end

        end

    endtask

endclass
