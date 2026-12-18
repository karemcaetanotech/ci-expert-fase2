import sys
import csv
import re
from pathlib import Path

folder = Path(sys.argv[1])
rows = []

for bit in range(32):
    log = (folder / f"bit_{bit}.log").read_text()

    match = re.search(
        r"Original=([0-9a-fA-F]+)\s+Faulty=([0-9a-fA-F]+)",
        log
    )

    if match is None:
        raise RuntimeError(f"Missing fault data: bit {bit}")

    original = int(match.group(1), 16)
    faulty = int(match.group(2), 16)

    valid = (
        (original ^ faulty) == (1 << bit)
        and f"[FAULT_INJECTION] Bit={bit}\n" in log
        and "Fault released" in log
        and "TOTAL=22 | PASSED=21 | FAILED=1" in log
    )

    rows.append([bit, hex(original), hex(faulty), int(valid)])

output = folder / "validation.csv"

with output.open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["bit", "original", "faulty", "validated"])
    writer.writerows(rows)

total = sum(row[3] for row in rows)

print(f"Validated experiments: {total}/32")
print(f"Validation rate: {total / 32 * 100:.2f}%")
print(f"CSV saved: {output}")

sys.exit(0 if total == 32 else 1)
