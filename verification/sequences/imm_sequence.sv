class imm_sequence extends uvm_sequence #(imm_item);

    `uvm_object_utils(imm_sequence)

    int num_vectors = 0;
    bit directed = 1;

    function new(string name = "imm_sequence");
        super.new(name);
    endfunction

    task send_vector(
        input logic [2:0] fmt,
        input logic [31:0] word
    );

        imm_item item;

        item = imm_item::type_id::create("directed_item");

        start_item(item);
        item.instruction = word;
        item.immediate_type = fmt;
        finish_item(item);

    endtask

    virtual task body();

        if (directed) begin

            // I-Type
            send_vector(1, 32'h7FF00000);
            send_vector(1, 32'h80000000);
            send_vector(1, 32'hFFF00000);
            send_vector(1, 32'h00000000);
            send_vector(1, 32'h12300000);

            // S-Type
            send_vector(2, 32'h7E000F80);
            send_vector(2, 32'h80000000);
            send_vector(2, 32'hFE000F80);
            send_vector(2, 32'h00000000);
            send_vector(2, 32'h00000100);

            // B-Type
            send_vector(3, 32'h7E000F80);
            send_vector(3, 32'h80000000);
            send_vector(3, 32'hFE000F80);
            send_vector(3, 32'h00000000);
            send_vector(3, 32'h00000100);

            // U-Type
            send_vector(4, 32'h00000FFF);
            send_vector(4, 32'h80000000);
            send_vector(4, 32'hFFFFFFFF);
            send_vector(4, 32'h12345000);

            // J-Type
            send_vector(5, 32'h7FFFF000);
            send_vector(5, 32'h80000000);
            send_vector(5, 32'hFFFFF000);
            send_vector(5, 32'h00000000);
            send_vector(5, 32'h00200000);

            // CSR-Type
            send_vector(6, 32'h80000000);
            send_vector(6, 32'hFFFFFFFF);
            send_vector(6, 32'h00018000);

            // Default
            send_vector(0, 32'hFFF00000);
            send_vector(7, 32'h7FF00000);

        end

        for (int i = 0; i < num_vectors; i++) begin

            imm_item item;

            item = imm_item::type_id::create("random_item");

            start_item(item);

            if (!item.randomize() with {
                immediate_type dist {
                    [1:6] :/ 90,
                    0 := 5,
                    7 := 5
                };
            })
                `uvm_fatal("IMM_SEQ", "Randomization failed")

            finish_item(item);

        end

    endtask

endclass
