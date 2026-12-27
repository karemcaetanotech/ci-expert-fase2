import re
import csv
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

base = Path("results/immediate_uvm")
out = Path("results/analysis/immediate")
out.mkdir(parents=True, exist_ok=True)

experiments = [
    ("Directed 29", base / "directed.log"),
    ("Random 1K", base / "random_1000_seed_42/simulation.log"),
    ("Random 10K", base / "random_10000_seed_42/simulation.log"),
    ("Random 100K", base / "random_100000_seed_42/simulation.log"),
    ("Hybrid 1029", base / "hybrid_1029_seed_42/simulation.log"),
    ("Final 29", base / "final_directed.log")
]

rows = []

for name, path in experiments:

    if not path.exists():
        print(f"Missing experiment: {name}")
        continue

    text = path.read_text()

    totals = re.search(
        r"TOTAL=(\d+)\s*\|\s*PASSED=(\d+)\s*\|\s*FAILED=(\d+)",
        text
    )

    coverage = re.search(
        r"Functional coverage:\s*([\d.]+)%",
        text
    )

    cpu = re.search(
        r"CPU Time:\s*([\d.]+) seconds",
        text
    )

    if not all([totals, coverage, cpu]):
        print(f"Incomplete experiment: {name}")
        continue

    rows.append([
        name,
        int(totals.group(1)),
        int(totals.group(2)),
        int(totals.group(3)),
        float(coverage.group(1)),
        float(cpu.group(1))
    ])

with open(out / "verification_summary.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "experiment", "vectors", "passed",
        "failed", "coverage", "cpu_seconds"
    ])
    writer.writerows(rows)

labels = [r[0] for r in rows]
coverage = [r[4] for r in rows]

plt.figure(figsize=(9, 5))

bars = plt.bar(labels, coverage, color="#4F46E5")

plt.ylim(0, 112)
plt.ylabel("Functional Coverage (%)")
plt.title("RVX Immediate Generator Verification")
plt.xticks(rotation=20)
plt.grid(axis="y", alpha=0.2)

for bar, value in zip(bars, coverage):
    plt.text(
        bar.get_x() + bar.get_width()/2,
        value + 2,
        f"{value:.2f}%",
        ha="center",
        fontsize=9
    )

plt.tight_layout()
plt.savefig(out / "coverage_comparison.png", dpi=300)
plt.savefig(out / "coverage_comparison.pdf")
plt.close()

random_rows = [r for r in rows if r[0].startswith("Random")]

if random_rows:
    plt.figure(figsize=(7, 4))
    plt.plot(
        [r[1] for r in random_rows],
        [r[5] for r in random_rows],
        marker="o"
    )
    plt.xscale("log")
    plt.xlabel("Number of test vectors")
    plt.ylabel("CPU time (seconds)")
    plt.title("Immediate Generator Verification Scalability")
    plt.grid(alpha=0.3)
    plt.tight_layout()
    plt.savefig(out / "scalability.png", dpi=300)
    plt.savefig(out / "scalability.pdf")
    plt.close()

print("Analysis completed.")
