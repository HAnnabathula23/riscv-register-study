# Draws slowdown.png from the saved results. Run with: python3 plot.py
import re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def read(filename):
    """Return {"chacha-rv32e": 12096, ...}. Stops at the first blank line."""
    text = open(filename).read().split("\n\n")[0]
    return {name: int(c) for name, c in re.findall(r"(\S+)\s+cycles=(\d+)", text)}

# (label, results file, color)
setups = [
    ("GCC 13.2", "results-gcc13.txt", "#8c8c8c"),
    ("GCC 16.2", "results-mac.txt", "#56b4e9"),
    ("GCC 16.2 + old setting", "results-mac-oldsched.txt", "#d55e00"),
]
programs = [("ChaCha20", "chacha"), ("SHA-256", "sha256")]

plt.rcParams.update({"font.size": 10, "axes.spines.top": False,
                     "axes.spines.right": False})
fig, ax = plt.subplots(figsize=(6, 3.8))
width = 0.26
for i, (label, filename, color) in enumerate(setups):
    cycles = read(filename)
    extra = [100 * (cycles[p + "-rv32e"] / cycles[p + "-rv32i"] - 1) for _, p in programs]
    bars = ax.bar([x + (i - 1) * width for x in range(len(programs))], extra,
                  width * 0.94, color=color, label=label)
    ax.bar_label(bars, fmt="%.1f%%", padding=2, fontsize=9)
    print(label, [round(e, 1) for e in extra])

ax.set_xticks(range(len(programs)), [name for name, _ in programs])
ax.tick_params(axis="x", length=0)
ax.set_ylim(0, 85)
ax.set_ylabel("Extra cycles with 16 registers (%)")
ax.set_title("One GCC setting brings back ChaCha20's slowdown,\nbut not SHA-256's",
             loc="left", fontsize=11)
ax.legend(frameon=False, fontsize=9, loc="upper right")
fig.tight_layout()
fig.savefig("slowdown.png", dpi=200)
