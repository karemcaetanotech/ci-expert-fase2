class br_sequence extends uvm_sequence #(br_item);

    `uvm_object_utils(br_sequence)

    bit directed = 1;
    bit balanced = 0;
    int unsigned num_vectors = 0;

    bit [2:0] operations[6] =
        '{3'b000, 3'b001, 3'b100,
          3'b101, 3'b110, 3'b111};

    function new(string name = "br_sequence");
        super.new(name);
    endfunction

    function bit [31:0] branch_instr(bit [2:0] f3);
        return {7'b0, 5'd2, 5'd1, f3, 5'b0, 7'h63};
    endfunction

    task send_case(bit [31:0] instruction,
                   bit [31:0] a,
                   bit [31:0] b);

        br_item item;

        item = br_item::type_id::create("directed_item");

        start_item(item);

        item.instruction = instruction;
        item.rs1_data = a;
        item.rs2_data = b;

        finish_item(item);

    endtask

    task body();

        br_item item;
        bit [31:0] instr;
        int unsigned kind;
        int unsigned relation;
        bit [6:0] opcode;
        bit [2:0] funct3;

        if (directed) begin

            foreach (operations[i]) begin

                instr = branch_instr(operations[i]);

                send_case(instr, 0, 0);
                send_case(instr, 0, 1);
                send_case(instr, 1, 0);
                send_case(instr, '1, 0);
                send_case(instr, 0, '1);
                send_case(instr, '1, '1);

                send_case(instr, 32'h80000000,
                                 32'h7fffffff);

                send_case(instr, 32'h7fffffff,
                                 32'h80000000);

                send_case(instr, 32'h80000000,
                                 32'hffffffff);

                send_case(instr, 32'hffffffff,
                                 32'h80000000);

            end

            send_case(branch_instr(2), 0, 0);
            send_case(branch_instr(3), 0, 0);

            send_case(32'h0000006f, 0, 0);
            send_case(32'h00008067, 0, 0);
            send_case(32'h00009067, 0, 0);
            send_case(32'h002081b3, 0, 0);
            send_case(32'hffffffff, 0, 0);

        end

        repeat (num_vectors) begin

            item = br_item::type_id::create("random_item");
            start_item(item);

            if (!balanced) begin

                if (!item.randomize())
                    `uvm_fatal("BR_SEQ", "Randomization failed")

            end else begin

                if (!std::randomize(kind, relation) with {
                    kind inside {[0:11]};
                    relation inside {[0:2]};
                })
                    `uvm_fatal("BR_SEQ", "Mode randomization failed")

                opcode = 7'h63;
                funct3 = 0;

                if (kind < 6)
                    funct3 = operations[kind];
                else begin
                    case (kind)
                        6: funct3 = 2;
                        7: funct3 = 3;
                        8: opcode = 7'h6f;
                        9: opcode = 7'h67;
                        10: begin
                            opcode = 7'h67;
                            funct3 = 1;
                        end
                        default: opcode = 7'h33;
                    endcase
                end

                if (!item.randomize() with {
                    instruction[6:0] == local::opcode;

                    if (local::opcode != 7'h6f)
                        instruction[14:12] == local::funct3;

                    if (local::relation == 0)
                        rs1_data == rs2_data;
                    else if (local::relation == 1)
                        rs1_data < rs2_data;
                    else
                        rs1_data > rs2_data;
                })
                    `uvm_fatal("BR_SEQ", "Balanced randomization failed")

            end

            finish_item(item);

        end

    endtask

endclass
