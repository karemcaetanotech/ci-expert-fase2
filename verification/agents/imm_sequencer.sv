class imm_sequencer extends uvm_sequencer #(imm_item);

    `uvm_component_utils(imm_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass
