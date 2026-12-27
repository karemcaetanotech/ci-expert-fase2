import csv
import re
import sys
from pathlib import Path

folder = Path(sys.argv[1])
levels = ["baseline", "registers", "full"]

def field(bit):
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

rows = []
summary = []

for level in levels:

    detected = 0
    unchanged = 0
    invalid = 0

    for bit in range(32):

        path = folder / level / f"bit_{bit}.log"
        text = path.read_text() if path.exists() else ""

        injection = re.search(
            r"\[FAULT_INJECTION\]\s+BIT=(\d+)"
            r"\s+ORIGINAL=([0-9a-fA-F]+)"
            r"\s+FAULTY=([0-9a-fA-F]+)",
            text
        )

        total = re.search(
            r"TOTAL=(\d+)\s*\|\s*PASSED=(\d+)"
            r"\s*\|\s*FAILED=(\d+)", text
        )

        errors = re.search(r"UVM_ERROR\s*:\s*(\d+)", text)
        fatals = re.search(r"UVM_FATAL\s*:\s*(\d+)", text)

        result = "INVALID"

        if injection and total and errors and fatals:

            injected_bit = int(injection.group(1))
            original = int(injection.group(2), 16)
            faulty = int(injection.group(3), 16)

            valid = (
                injected_bit == bit
                and original == 0x002081b3
                and original ^ faulty == (1 << bit)
                and "[FAULT_INJECTION] Instruction restored" in text
                and int(fatals.group(1)) == 0
            )

            counts = tuple(map(int, total.groups()))

            if valid:
                if counts == (42, 41, 1) and int(errors.group(1)) == 1:
                    if "FAIL |" in text:
                        result = "DETECTED"

                elif counts == (42, 42, 0) and int(errors.group(1)) == 0:
                    result = "NO_OBSERVABLE_CHANGE"

        if result == "DETECTED":
            detected += 1
        elif result == "NO_OBSERVABLE_CHANGE":
            unchanged += 1
        else:
            invalid += 1

        rows.append([level, bit, field(bit), result])

    rate = f"{100 * detected / 32:.2f}" if invalid == 0 else "N/A"

    summary.append([
        level, 32, detected, unchanged, invalid, rate
    ])

with (folder / "per_bit.csv").open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["level", "bit", "field", "result"])
    writer.writerows(rows)

with (folder / "summary.csv").open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow([
        "level", "injected", "detected",
        "no_observable_change", "invalid", "detection_rate"
    ])
    writer.writerows(summary)

print("\n===== OBSERVABILITY EXPERIMENT =====")

for level, injected, detected, unchanged, invalid, rate in summary:
    print(
        f"{level:10s} | Detected: {detected}/{injected}"
        f" | Unchanged: {unchanged}"
        f" | Invalid: {invalid}"
        f" | Rate: {rate}%"
    )

print("\n===== DETECTION BY FIELD =====")

for name in ["opcode", "rd", "funct3", "rs1", "rs2", "funct7"]:
    print(name, end=": ")

    for level in levels:
        selected = [
            r for r in rows if r[0] == level and r[2] == name
        ]
        count = sum(r[3] == "DETECTED" for r in selected)
        print(f"{level}={count}/{len(selected)}", end="  ")

    print()
