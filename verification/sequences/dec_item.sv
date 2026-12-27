class dec_item extends uvm_sequence_item;

    rand bit [31:0] instruction;

    logic [10:0] class_flags;
    logic [2:0] immediate_type;
    logic illegal_instruction;

    logic [4:0] rd_address;
    logic [4:0] rs1_address;
    logic [4:0] rs2_address;
    logic [3:0] alu_operation;


    `uvm_object_utils_begin(dec_item)
        `uvm_field_int(instruction, UVM_DEFAULT)
        `uvm_field_int(class_flags, UVM_DEFAULT)
        `uvm_field_int(immediate_type, UVM_DEFAULT)
        `uvm_field_int(illegal_instruction, UVM_DEFAULT)
        `uvm_field_int(rd_address, UVM_DEFAULT)
        `uvm_field_int(rs1_address, UVM_DEFAULT)
        `uvm_field_int(rs2_address, UVM_DEFAULT)
        `uvm_field_int(alu_operation, UVM_DEFAULT)
    `uvm_object_utils_end

    function new(string name = "dec_item");
        super.new(name);
    endfunction

endclass
