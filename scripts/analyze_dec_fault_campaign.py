from pathlib import Path
from collections import defaultdict
import re
import csv

folder = Path("results/decoder_uvm/fault_campaign")

rows = []
groups = defaultdict(list)

def field_name(bit):

    if bit <= 6:
        return "opcode"
    if bit <= 11:
        return "rd"
    if bit <= 14:
        return "funct3"
    if bit <= 19:
        return "rs1"
    if bit <= 24:
        return "rs2"
    return "funct7"

for bit in range(32):

    path = folder / f"bit_{bit}.log"
    text = path.read_text() if path.exists() else ""

    totals = re.search(
        r"TOTAL=(\d+)\s*\|\s*PASSED=(\d+)\s*\|\s*FAILED=(\d+)",
        text
    )

    fault = re.search(
        r"BIT=(\d+) ORIGINAL=([0-9a-fA-F]+) FAULTY=([0-9a-fA-F]+)",
        text
    )

    errors = re.search(r"UVM_ERROR\s*:\s*(\d+)", text)
    fatals = re.search(r"UVM_FATAL\s*:\s*(\d+)", text)

    status = "INVALID_RUN"

    if (
        totals and fault and errors and fatals
        and int(fault.group(1)) == bit
        and int(fault.group(2), 16) == 0x002081B3
        and int(fault.group(3), 16) == (0x002081B3 ^ (1 << bit))
        and fatals.group(1) == "0"
        and "Instruction restored" in text
    ):

        if totals.groups() == ("42", "41", "1") and errors.group(1) == "1":
            status = "DETECTED"

        elif totals.groups() == ("42", "42", "0") and errors.group(1) == "0":
            status = "NO_OBSERVABLE_CHANGE"

    field = field_name(bit)

    rows.append([bit, field, status])
    groups[field].append(status)

    print(f"BIT {bit:02d} | {field:7s} | {status}")

with open(folder / "summary.csv", "w") as f:

    writer = csv.writer(f)
    writer.writerow(["bit", "field", "status"])
    writer.writerows(rows)

print("\n===== RESULTS BY INSTRUCTION FIELD =====")

for field, statuses in groups.items():

    detected = statuses.count("DETECTED")
    invalid = statuses.count("INVALID_RUN")

    print(
        f"{field:7s}: {detected}/{len(statuses)} detected"
        f" | invalid runs: {invalid}"
    )

detected = sum(r[2] == "DETECTED" for r in rows)
invalid = sum(r[2] == "INVALID_RUN" for r in rows)

print(f"\nDetected faults: {detected}/32")
print(f"Invalid runs: {invalid}")

if invalid:
    print("Campaign requires investigation.")
else:
    print(f"Detection rate: {100 * detected / 32:.2f}%")
