package imm_ref_pkg;

    function automatic logic [31:0] sign_extend(
        input logic [31:0] raw,
        input int width
    );
        logic [31:0] mask;
        mask = 32'h1 << (width - 1);
        return (raw ^ mask) - mask;
    endfunction

    function automatic logic [31:0] predict(
        input logic [31:0] word,
        input logic [2:0] fmt
    );

        logic [31:0] raw;

        case (fmt)

            3'd2: begin
                raw = ((word >> 25) & 32'h7F) * 32 +
                      ((word >> 7) & 32'h1F);
                return sign_extend(raw, 12);
            end

            3'd3: begin
                raw = ((word >> 31) & 1) * 4096 +
                      ((word >> 7) & 1) * 2048 +
                      ((word >> 25) & 63) * 32 +
                      ((word >> 8) & 15) * 2;
                return sign_extend(raw, 13);
            end

            3'd4:
                return word & 32'hFFFFF000;

            3'd5: begin
                raw = ((word >> 31) & 1) * 1048576 +
                      ((word >> 12) & 255) * 4096 +
                      ((word >> 20) & 1) * 2048 +
                      ((word >> 21) & 1023) * 2;
                return sign_extend(raw, 21);
            end

            3'd6:
                return (word >> 15) & 31;

            default: begin
                raw = (word >> 20) & 32'hFFF;
                return sign_extend(raw, 12);
            end

        endcase

    endfunction

endpackage
