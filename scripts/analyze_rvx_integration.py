import csv
import re
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

src = Path("results/rvx_integration")
out = Path("results/analysis/integration")
rows = []

expected = [7, 13, 1, 7, 76, 7]

for wait in [0, 1, 3, 7]:

    text = (src / f"wait_{wait}.log").read_text()

    total = re.search(
        r"TOTAL=(\d+) \| PASSED=(\d+) \| FAILED=(\d+)",
        text
    )
    cycles = re.search(r"CYCLES=(\d+)", text)

    writes = re.findall(
        r"PASS \| WRITE=(\d+) ADDRESS=([0-9a-fA-F]+)"
        r" DATA=([0-9a-fA-F]+)", text
    )

    assert total and total.groups() == ("6", "6", "0")
    assert cycles and len(writes) == 6

    for i, (index, addr, data) in enumerate(writes):
        assert int(index) == i
        assert int(addr, 16) == 0x100 + 4*i
        assert int(data, 16) == expected[i]

    rows.append([wait, int(cycles.group(1)), 6, 6, 0])

    print(f"WAIT={wait} CYCLES={cycles.group(1)} PASS=6/6")

with (out / "memory_latency_summary.csv").open("w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["wait_cycles", "observed_cycles",
                "total", "passed", "failed"])
    w.writerows(rows)

fig, ax = plt.subplots(figsize=(6.5, 4))

ax.plot([r[0] for r in rows],
        [r[1] for r in rows],
        marker="o", linewidth=2)

ax.set_xlabel("Additional memory wait cycles")
ax.set_ylabel("Observed execution cycles")
ax.set_title("RVX Integration: Memory Latency")
ax.grid(alpha=0.3)

for r in rows:
    ax.annotate(str(r[1]), (r[0], r[1]),
                xytext=(0, 8), textcoords="offset points",
                ha="center")

fig.tight_layout()
fig.savefig(out / "memory_latency.png", dpi=300)
fig.savefig(out / "memory_latency.pdf")

print("SUCCESS: Integration analysis completed.")
