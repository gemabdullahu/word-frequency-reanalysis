"""Figure 1: word-frequency effect in naming and lexical decision.
Run after analysis.R, from the repository's top folder:  python analysis/make_figure.py
"""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parents[1]
pm = pd.read_csv(root / "results" / "participant_means.csv")
est = pd.read_csv(root / "results" / "model_estimates_ms.csv")
eff = pd.read_csv(root / "results" / "frequency_effect_by_task.csv").set_index("task")
n = pm.groupby("task").id.nunique()

plt.rcParams.update({"font.size": 9, "axes.titlesize": 9, "axes.labelsize": 9, "xtick.labelsize": 7, "ytick.labelsize": 7,
                     "axes.spines.top": False, "axes.spines.right": False, "savefig.dpi": 400, "savefig.bbox": "tight"})
names = {"naming": "Word naming", "lexdec": "Lexical decision"}
fig, axes = plt.subplots(1, 2, figsize=(6.5, 3.2), sharey=True)
for ax, task, letter in zip(axes, ["naming", "lexdec"], "ab"):
    wide = pm[pm.task == task].pivot(index="id", columns="frequency", values="mean_rt_ms")
    for _, r in wide.iterrows():
        ax.plot([0, 1], [r["low"], r["high"]], color="#B0B0B0", lw=0.7, zorder=1)
    e = est[est.task == task].set_index("frequency").loc[["low", "high"]]
    ax.errorbar([0, 1], e.rt_ms, yerr=[e.rt_ms - e.lo_ms, e.hi_ms - e.rt_ms], color="black",
                marker="o", ms=5, lw=1.6, capsize=3, zorder=3)
    ax.set_xticks([0, 1], ["Low", "High"]); ax.set_xlim(-0.3, 1.3); ax.set_xlabel("Word frequency")
    ax.set_title(f"{names[task]} (n = {n[task]})\nlow-frequency words {eff.loc[task, 'diff_ms']:.0f} ms slower", loc="left")
    ax.text(-0.18, 1.02, letter, transform=ax.transAxes, fontweight="bold", fontsize=10, ha="left", va="bottom")
axes[0].set_ylabel("Response time (ms)"); axes[0].set_ylim(500, 1700)
axes[0].text(0.03, 0.97, "grey lines: participant means\nblack: model estimate ± 95% CI", transform=axes[0].transAxes,
             fontsize=8, color="#6B6B6B", ha="left", va="top")
fig.tight_layout(w_pad=2.5)
(root / "figures").mkdir(exist_ok=True)
fig.savefig(root / "figures" / "figure1_frequency_effect.png")
print("saved figures/figure1_frequency_effect.png")
