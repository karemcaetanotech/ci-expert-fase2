import csv
import re
from pathlib import Path

src = Path("results/branch_uvm/fault_campaign_rs1_zero")
out = Path("results/analysis/branch")
out.mkdir(parents=True, exist_ok=True)

rows = []
summary = []

ops = [("BEQ", 0), ("BNE", 1), ("BLT", 4),
       ("BGE", 5), ("BLTU", 6), ("BGEU", 7)]

for i, (op, f3) in enumerate(ops):
    detected = unchanged = invalid = disagreements = 0
    status = (src / op / "execution_status.txt").read_text().splitlines()

    for bit in range(32):
        text = (src / op / f"bit_{bit}.log").read_text()
        fault = 1 << bit
        instr = 0x00208063 | (f3 << 12)

        injection = (
            f"TXN={i*10} BIT={bit} INSTR={instr:08x} "
            f"ORIGINAL=00000000 FAULTY={fault:08x} "
            f"OBSERVED={fault:08x} RS2=00000000"
        )

        valid = (
            injection.lower() in text.lower()
            and "[FAULT_INJECTION] Operand restored: 00000000" in text
            and f"BIT={bit} EXIT=0" in status
            and re.search(r"UVM_FATAL\s*:\s*0\b", text)
        )

        expected = op in ("BEQ", "BNE") or (
            op in ("BLT", "BGE") and bit == 31
        )

        result = "INVALID"

        if valid:
            if ("TOTAL=67 | PASSED=66 | FAILED=1" in text
                and "FAIL |" in text
                and re.search(r"UVM_ERROR\s*:\s*1\b", text)):
                result = "DETECTED"

            elif ("TOTAL=67 | PASSED=67 | FAILED=0" in text
                  and re.search(r"UVM_ERROR\s*:\s*0\b", text)):
                result = "NO_OBSERVABLE_CHANGE"

        detected += result == "DETECTED"
        unchanged += result == "NO_OBSERVABLE_CHANGE"
        invalid += result == "INVALID"

        if result != "INVALID":
            disagreements += (result == "DETECTED") != expected

        rows.append([op, bit, result, int(expected)])

    summary.append([op, 32, detected, unchanged, invalid,
                    disagreements, 100*detected/32])

    print(f"{op}: {detected}/32 detected | "
          f"Invalid={invalid} | Disagreements={disagreements}")

with (out / "fault_campaign_per_bit.csv").open("w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["instruction", "bit", "result", "predicted_detection"])
    w.writerows(rows)

with (out / "fault_campaign_summary.csv").open("w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["instruction", "injected", "detected",
                "no_observable_change", "invalid",
                "prediction_disagreements", "detection_rate"])
    w.writerows(summary)

print("Total injections:", len(rows))
print("Total detected:", sum(r[2] for r in summary))
print("Total invalid:", sum(r[4] for r in summary))
