import csv
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

out = Path("results/analysis/decoder")

with (out / "observability_summary.csv").open() as f:
    rows = list(csv.DictReader(f))

if any(int(r["invalid"]) != 0 for r in rows):
    raise SystemExit("Invalid simulation results.")

labels = ["Baseline", "Register checks", "Full observation"]
rates = [float(r["detection_rate"]) for r in rows]

plt.rcParams.update({"font.size": 11})

fig, ax = plt.subplots(figsize=(6.5, 4))

bars = ax.bar(
    labels, rates,
    color=["#64748b", "#2563eb", "#15803d"],
    width=0.55
)

ax.set_ylabel("Fault detection rate (%)")
ax.set_xlabel("Observability level")
ax.set_ylim(0, 115)
ax.set_title("Instruction Decoder Fault Observability")
ax.grid(axis="y", alpha=0.25)
ax.set_axisbelow(True)

for bar, row in zip(bars, rows):
    ax.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + 2,
        f'{float(row["detection_rate"]):.2f}%\n'
        f'({row["detected"]}/32)',
        ha="center", fontsize=10
    )

fig.tight_layout()

fig.savefig(
    out / "fault_observability.png", dpi=300
)

fig.savefig(
    out / "fault_observability.pdf"
)

print("SUCCESS: Observability charts generated.")
