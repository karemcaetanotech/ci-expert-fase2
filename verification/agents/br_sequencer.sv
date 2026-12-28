class br_sequencer extends uvm_sequencer #(br_item);

    `uvm_component_utils(br_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass
