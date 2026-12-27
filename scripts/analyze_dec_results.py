import csv
import re
import statistics
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

source = Path("results/decoder_uvm/extended_regression_equal_budget")
out = Path("results/analysis/decoder")
out.mkdir(parents=True, exist_ok=True)

modes = ["uniform", "balanced", "hybrid"]
seeds = [7, 42, 123]
rows = []

for mode in modes:
    for seed in seeds:

        path = source / f"{mode}_seed_{seed}.log"
        text = path.read_text()

        total = re.search(
            r"TOTAL=(\d+)\s*\|\s*PASSED=(\d+)"
            r"\s*\|\s*FAILED=(\d+)", text
        )

        coverage = re.search(
            r"Functional coverage:\s*([\d.]+)%", text
        )

        cpu = re.search(
            r"CPU Time:\s*([\d.]+) seconds", text
        )

        errors = re.search(r"UVM_ERROR\s*:\s*(\d+)", text)
        fatals = re.search(r"UVM_FATAL\s*:\s*(\d+)", text)

        if not all([total, coverage, cpu, errors, fatals]):
            raise SystemExit(f"Incomplete result: {path}")

        n, passed, failed = map(int, total.groups())

        if (n, passed, failed) != (1000, 1000, 0):
            raise SystemExit(f"Unexpected test result: {path}")

        if int(errors.group(1)) or int(fatals.group(1)):
            raise SystemExit(f"UVM error: {path}")

        rows.append([
            mode, seed, n, passed, failed,
            float(coverage.group(1)),
            float(cpu.group(1))
        ])

with (out / "verification_summary.csv").open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow([
        "strategy", "seed", "vectors", "passed",
        "failed", "coverage", "cpu_seconds"
    ])
    writer.writerows(rows)

summary = []

for mode in modes:
    selected = [r for r in rows if r[0] == mode]

    coverage = [r[5] for r in selected]
    times = [r[6] for r in selected]

    summary.append([
        mode,
        statistics.mean(coverage),
        statistics.stdev(coverage),
        statistics.mean(times)
    ])

with (out / "strategy_summary.csv").open("w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow([
        "strategy", "mean_coverage",
        "coverage_stdev", "mean_cpu_seconds"
    ])
    writer.writerows(summary)

print("===== VERIFICATION STRATEGY COMPARISON =====")

for mode, coverage, deviation, cpu in summary:
    print(
        f"{mode:10s} | Coverage={coverage:.2f}%"
        f" | SD={deviation:.2f}"
        f" | Mean CPU={cpu:.3f}s"
    )

print(f"Total vectors: {sum(r[2] for r in rows)}")
print(f"Total passed: {sum(r[3] for r in rows)}")
print(f"Total failed: {sum(r[4] for r in rows)}")

fig, ax = plt.subplots(figsize=(6.5, 4))

ax.bar(
    ["Uniform", "Balanced", "Hybrid"],
    [r[1] for r in summary],
    yerr=[r[2] for r in summary],
    capsize=5,
    color=["#64748b", "#2563eb", "#15803d"]
)

for i, row in enumerate(summary):
    ax.text(i, row[1] + row[2] + 2,
            f"{row[1]:.2f}%", ha="center")

ax.set_ylim(0, 115)
ax.set_ylabel("Mean functional coverage (%)")
ax.set_title("Verification Strategy Comparison")
ax.grid(axis="y", alpha=0.25)
ax.set_axisbelow(True)

fig.tight_layout()

fig.savefig(out / "strategy_comparison.png", dpi=300)
fig.savefig(out / "strategy_comparison.pdf")

print("SUCCESS: Analysis and charts generated.")
