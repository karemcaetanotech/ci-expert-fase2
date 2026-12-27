class dec_monitor extends uvm_monitor;

    `uvm_component_utils(dec_monitor)

    virtual dec_if vif;

    uvm_analysis_port #(dec_item) analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual dec_if)::get(
            this, "", "vif", vif))
            `uvm_fatal("DEC_MONITOR", "Interface not configured")

    endfunction

    task run_phase(uvm_phase phase);

        dec_item item;

        forever begin

            @(posedge vif.clk);

            if (vif.valid === 1'b1) begin

                item = dec_item::type_id::create("observed_item");

                item.instruction = vif.instruction;
                item.immediate_type = vif.immediate_type;
                item.class_flags = vif.class_flags;
                item.illegal_instruction = vif.illegal_instruction;
                item.rd_address = vif.rd_address;
                item.rs1_address = vif.rs1_address;
                item.rs2_address = vif.rs2_address;
                item.alu_operation = vif.alu_operation;

                analysis_port.write(item);

            end

        end

    endtask

endclass
