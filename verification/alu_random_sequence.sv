`ifndef ALU_RANDOM_SEQUENCE_SV
`define ALU_RANDOM_SEQUENCE_SV

class alu_random_sequence extends uvm_sequence #(alu_item);

    `uvm_object_utils(alu_random_sequence)

    int unsigned num_vectors = 1000;

    function new(string name = "alu_random_sequence");
        super.new(name);
    endfunction

    virtual task body();

        alu_item item;

        for (int unsigned i = 0; i < num_vectors; i++) begin

            item = alu_item::type_id::create(
                $sformatf("random_item_%0d", i));

            start_item(item);

            if (!item.randomize() with {

                solve alu_operation_code before alu_2nd_operand_source;
                solve alu_2nd_operand_source before immediate;

                if (alu_operation_code != 4'h8)
                    alu_2nd_operand_source dist {
                        1'b0 := 50,
                        1'b1 := 50
                    };

                alu_operation_code inside {
                    4'h0, 4'h1, 4'h2, 4'h3,
                    4'h4, 4'h5, 4'h6, 4'h7,
                    4'h8, 4'hD
                };

                if (alu_operation_code == 4'h8)
                    alu_2nd_operand_source == 1'b1;

                if (alu_2nd_operand_source == 1'b0) {
                    if (alu_operation_code inside {
                        4'h1, 4'h5, 4'hD
                    })
                        immediate[31:5] == 27'b0;
                    else
                        immediate[31:12] ==
                            {20{immediate[11]}};
                }
            }) begin
                `uvm_fatal("ALU_RANDOM",
                    "Transaction randomization failed")
            end

            finish_item(item);

        end

        `uvm_info("ALU_RANDOM",
            $sformatf("Generated %0d random vectors",
                num_vectors), UVM_LOW)

    endtask

endclass

`endif
