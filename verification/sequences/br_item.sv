class br_item extends uvm_sequence_item;

    rand bit [31:0] instruction;
    rand bit [31:0] rs1_data;
    rand bit [31:0] rs2_data;

    logic is_branch;
    logic is_jump;
    logic condition_satisfied;
    logic take_branch;

    `uvm_object_utils_begin(br_item)
        `uvm_field_int(instruction, UVM_DEFAULT)
        `uvm_field_int(rs1_data, UVM_DEFAULT)
        `uvm_field_int(rs2_data, UVM_DEFAULT)
        `uvm_field_int(is_branch, UVM_DEFAULT)
        `uvm_field_int(is_jump, UVM_DEFAULT)
        `uvm_field_int(condition_satisfied, UVM_DEFAULT)
        `uvm_field_int(take_branch, UVM_DEFAULT)
    `uvm_object_utils_end

    function new(string name = "br_item");
        super.new(name);
    endfunction

endclass
