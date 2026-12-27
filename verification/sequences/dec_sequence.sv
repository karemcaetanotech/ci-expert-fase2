class dec_sequence extends uvm_sequence #(dec_item);

    `uvm_object_utils(dec_sequence)

    int num_vectors = 0;
    bit directed = 1;
    bit balanced = 0;

    function new(string name = "dec_sequence");
        super.new(name);
    endfunction

    task send_vector(input bit [31:0] word);

        dec_item item;

        item = dec_item::type_id::create("directed_item");

        start_item(item);
        item.instruction = word;
        finish_item(item);

    endtask

    virtual task body();

        if (directed) begin

            send_vector(32'h002081B3);
            send_vector(32'h00108193);
            send_vector(32'h0000A183);
            send_vector(32'h0020A023);
            send_vector(32'h00208063);
            send_vector(32'h000000EF);
            send_vector(32'h000080E7);
            send_vector(32'h000001B7);
            send_vector(32'h00000197);
            send_vector(32'h0FF0000F);
            send_vector(32'h00000073);
            send_vector(32'h340091F3);
            send_vector(32'h00000000);

            // Negative tests

            send_vector(32'h00003023);
            send_vector(32'h00003003);
            send_vector(32'h00001067);
            send_vector(32'h00002063);
            send_vector(32'h02000033);
            send_vector(32'h02001013);
            send_vector(32'h00200073);
            send_vector(32'h0000100F);

            // EBREAK and MRET

            send_vector(32'h00100073);
            send_vector(32'h30200073);

            // Arithmetic funct3 combinations

            for (int i = 0; i < 8; i++) begin
                send_vector(32'h00000033 | (i << 12));
                send_vector(32'h00000013 | (i << 12));
            end

            // SUB, SRA, SRAI

            send_vector(32'h40000033);
            send_vector(32'h40005033);
            send_vector(32'h40005013);

        end

        for (int i = 0; i < num_vectors; i++) begin

            dec_item item;
            int choice;
            bit [6:0] target_opcode;

            item = dec_item::type_id::create("random_item");

            start_item(item);

            if (balanced) begin

                choice = $urandom_range(11, 0);

                case (choice)
                    0: target_opcode = 7'h33;
                    1: target_opcode = 7'h13;
                    2: target_opcode = 7'h03;
                    3: target_opcode = 7'h23;
                    4: target_opcode = 7'h63;
                    5: target_opcode = 7'h6F;
                    6: target_opcode = 7'h67;
                    7: target_opcode = 7'h37;
                    8: target_opcode = 7'h17;
                    9: target_opcode = 7'h0F;
                    10: target_opcode = 7'h73;
                    default: target_opcode = 0;
                endcase

                if (choice == 11) begin

                    if (!item.randomize() with {
                        !(instruction[6:0] inside {
                            7'h33,7'h13,7'h03,7'h23,
                            7'h63,7'h6F,7'h67,7'h37,
                            7'h17,7'h0F,7'h73
                        });
                    })
                        `uvm_fatal("DEC_SEQ", "Randomization failed")

                end
                else begin

                    if (!item.randomize() with {
                        instruction[6:0] == local::target_opcode;
                    })
                        `uvm_fatal("DEC_SEQ", "Randomization failed")

                end

            end
            else begin

                if (!item.randomize())
                    `uvm_fatal("DEC_SEQ", "Randomization failed")

            end

            finish_item(item);

        end

    endtask

endclass
