module rvx_integration_tb;

    logic clock = 0;
    logic reset = 1;

    always #5 clock = ~clock;

    wire [31:0] rw_address;
    wire read_request;
    wire write_request;
    wire [31:0] write_data;
    wire [3:0] write_strobe;

    logic [31:0] read_data = 32'h00000013;
    logic read_response = 0;
    logic write_response = 0;

    logic [31:0] memory[0:255];

    logic [31:0] expected[0:5];

    int stores = 0;
    int cycles = 0;
    bit done = 0;

    rvx_core #(
        .BOOT_ADDRESS(32'h00000000)
    ) dut (
        .clock(clock),
        .reset(reset),
        .halt(1'b0),
        .rw_address(rw_address),
        .read_data(read_data),
        .read_request(read_request),
        .read_response(read_response),
        .write_data(write_data),
        .write_strobe(write_strobe),
        .write_request(write_request),
        .write_response(write_response),
        .irq_external(1'b0),
        .irq_external_response(),
        .irq_timer(1'b0),
        .irq_timer_response(),
        .irq_software(1'b0),
        .irq_software_response(),
        .irq_fast(16'b0),
        .irq_fast_response(),
        .real_time_clock(64'b0)
    );

    initial begin

        for (int i = 0; i < 256; i++)
            memory[i] = 32'h00000013;

        $readmemh(
            "verification/programs/rvx_integration.hex",
            memory, 0, 22
        );

        expected[0] = 7;
        expected[1] = 13;
        expected[2] = 1;
        expected[3] = 7;
        expected[4] = 76;
        expected[5] = 7;

        repeat (3) @(negedge clock);

        reset = 0;

    end


    int mem_wait = 0;
    int remaining = 0;

    bit pending = 0;
    bit pending_write = 0;

    logic [31:0] pending_addr;
    logic [31:0] pending_data;
    logic [3:0] pending_strobe;

    initial begin
        void'($value$plusargs("MEM_WAIT=%d", mem_wait));

        if (mem_wait < 0 || mem_wait > 10)
            $fatal(1, "Invalid memory wait");

        $display("MEM_WAIT=%0d", mem_wait);
    end

    task automatic complete_read(input logic [31:0] addr);

        if ($isunknown(addr) || addr[1:0] != 0 ||
            addr >= 1024)
            $fatal(1, "Invalid read address: %h", addr);

        read_data <= memory[addr[9:2]];
        read_response <= 1;

        if ($test$plusargs("TRACE"))
            $display("READ | ADDRESS=%h DATA=%h",
                addr, memory[addr[9:2]]);

    endtask

    task automatic complete_write(
        input logic [31:0] addr,
        input logic [31:0] data,
        input logic [3:0] strobe
    );

        if (stores >= 6)
            $fatal(1, "Unexpected extra write");

        if (addr !== (32'h100 + stores*4) ||
            strobe !== 4'b1111 ||
            data !== expected[stores])
            $fatal(1,
                "FAIL | WRITE=%0d ADDR=%h DATA=%h EXPECTED=%h",
                stores, addr, data, expected[stores]);

        memory[addr[9:2]] <= data;

        write_response <= 1;

        $display("PASS | WRITE=%0d ADDRESS=%h DATA=%h",
                 stores, addr, data);

        stores++;

        if (stores == 6)
            done = 1;

    endtask

    always @(posedge clock) begin

        read_response <= 0;
        write_response <= 0;

        if (reset) begin

            read_data <= 32'h00000013;
            pending = 0;

        end else begin

            cycles++;

            if (pending) begin

                if (remaining == 1) begin

                    if (pending_write)
                        complete_write(
                            pending_addr, pending_data,
                            pending_strobe);
                    else
                        complete_read(pending_addr);

                    pending = 0;

                end else
                    remaining--;

            end else begin

                if (read_request && write_request)
                    $fatal(1, "Concurrent memory requests");

                if (read_request || write_request) begin

                    if (mem_wait == 0) begin

                        if (write_request)
                            complete_write(
                                rw_address, write_data,
                                write_strobe);
                        else
                            complete_read(rw_address);

                    end else begin

                        pending = 1;
                        remaining = mem_wait;

                        pending_write = write_request;
                        pending_addr = rw_address;
                        pending_data = write_data;
                        pending_strobe = write_strobe;

                    end

                end

            end

        end

    end

    initial begin

        wait(done);

        repeat (4) @(negedge clock);

        $display("==============================");
        $display("RVX INTEGRATED VERIFICATION");
        $display("TOTAL=6 | PASSED=%0d | FAILED=0", stores);
        $display("CYCLES=%0d", cycles);
        $display("==============================");

        $finish;

    end

    initial begin

        repeat (300) @(negedge clock);
        $fatal(1, "Integration test timeout");

    end

endmodule
