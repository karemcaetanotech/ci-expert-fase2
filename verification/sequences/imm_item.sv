class imm_item extends uvm_sequence_item;

    rand bit [31:0] instruction;
    rand bit [2:0] immediate_type;

    logic [31:0] immediate_output;

    `uvm_object_utils_begin(imm_item)
        `uvm_field_int(instruction, UVM_DEFAULT)
        `uvm_field_int(immediate_type, UVM_DEFAULT)
        `uvm_field_int(immediate_output, UVM_DEFAULT)
    `uvm_object_utils_end

    function new(string name = "imm_item");
        super.new(name);
    endfunction

endclass
