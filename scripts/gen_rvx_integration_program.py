from pathlib import Path

def addi(rd, rs1, imm):
    return ((imm & 0xfff) << 20) | (rs1 << 15) | (rd << 7) | 0x13

def alu(rd, rs1, rs2, funct7=0):
    return (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (rd << 7) | 0x33

def sw(rs2, rs1, imm):
    imm &= 0xfff
    return (
        ((imm >> 5) << 25) | (rs2 << 20) |
        (rs1 << 15) | (2 << 12) |
        ((imm & 31) << 7) | 0x23
    )

def branch(rs1, rs2, funct3, imm):
    imm &= 0x1fff
    return (
        (((imm >> 12) & 1) << 31) |
        (((imm >> 5) & 63) << 25) |
        (rs2 << 20) | (rs1 << 15) |
        (funct3 << 12) |
        (((imm >> 1) & 15) << 8) |
        (((imm >> 11) & 1) << 7) | 0x63
    )

def jal(rd, imm):
    imm &= 0x1fffff
    return (
        (((imm >> 20) & 1) << 31) |
        (((imm >> 1) & 1023) << 21) |
        (((imm >> 11) & 1) << 20) |
        (((imm >> 12) & 255) << 12) |
        (rd << 7) | 0x6f
    )

program = [
    addi(1, 0, 10),       # 00: x1 = 10
    addi(2, 0, -3),       # 04: x2 = -3
    alu(3, 1, 2),         # 08: x3 = 7
    alu(4, 1, 2, 0x20),   # 0c: x4 = 13
    addi(5, 0, 256),      # 10: signature address
    sw(3, 5, 0),          # 14: store 7
    sw(4, 5, 4),          # 18: store 13
    branch(3, 4, 0, 8),   # 1c: BEQ not taken
    addi(6, 0, 1),        # 20: x6 = 1
    branch(3, 4, 1, 8),   # 24: BNE taken
    addi(6, 0, 99),       # 28: skipped
    sw(6, 5, 8),          # 2c: store 1
    branch(2, 1, 4, 8),   # 30: BLT taken
    addi(6, 0, 99),       # 34: skipped
    addi(6, 6, 2),        # 38: x6 = 3
    branch(2, 1, 6, 8),   # 3c: BLTU not taken
    addi(6, 6, 4),        # 40: x6 = 7
    sw(6, 5, 12),         # 44: store 7
    jal(7, 8),            # 48: x7 = 0x4c, jump
    addi(6, 0, 99),       # 4c: skipped
    sw(7, 5, 16),         # 50: store return address
    sw(6, 5, 20),         # 54: store 7
    jal(0, 0),            # 58: terminal loop
]

path = Path("verification/programs/rvx_integration.hex")

path.write_text(
    "".join(f"{instruction:08x}\n" for instruction in program)
)

print(f"SUCCESS: {len(program)} instructions generated.")
