import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

out = Path("results/analysis/branch")

with (out / "fault_campaign_summary.csv").open() as f:
    rows = list(csv.DictReader(f))

assert all(int(r["invalid"]) == 0 for r in rows)
assert all(int(r["prediction_disagreements"]) == 0 for r in rows)

fig, ax = plt.subplots(figsize=(7, 4))

bars = ax.bar(
    [r["instruction"] for r in rows],
    [float(r["detection_rate"]) for r in rows],
    color="#2563eb"
)

for bar, r in zip(bars, rows):
    ax.text(bar.get_x()+bar.get_width()/2,
            bar.get_height()+2,
            f'{r["detected"]}/32', ha="center")

ax.set_ylim(0, 115)
ax.set_ylabel("Fault detection rate (%)")
ax.set_xlabel("Branch instruction")
ax.set_title("Branch Fault Sensitivity: RS1 = RS2 = 0")
ax.grid(axis="y", alpha=0.25)
ax.set_axisbelow(True)

fig.tight_layout()

fig.savefig(out / "fault_sensitivity.png", dpi=300)
fig.savefig(out / "fault_sensitivity.pdf")

print("SUCCESS: Charts generated.")
