import os
import matplotlib.pyplot as plt
import matplotlib.patches as patches

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 7.2), dpi=200)
fig.patch.set_facecolor("white")
fig.suptitle(
    "Glass_Box.jl — Phase 2: Interval Algebra, Carving & Causal Provenance DAG",
    fontsize=15, fontweight="bold", color="#1f2937", y=0.97
)

# ------------------------------------------------------------------------------
# Panel A (Left): June Horizon Timeline Carving & Allen Relations
# ------------------------------------------------------------------------------
ax1.set_title("A. Half-Open Interval Carving & Allen Seam Verification (June 2026)",
              fontsize=11.5, fontweight="bold", color="#374151", pad=12)
ax1.set_xlim(0.5, 31.5)
ax1.set_ylim(0.3, 5.7)
ax1.set_xlabel("June 2026 Day", fontsize=10, color="#374151")
ax1.set_xticks([1, 6, 11, 16, 21, 26, 31])
ax1.set_xticklabels(["Jun 1", "Jun 6", "Jun 11", "Jun 16", "Jun 21", "Jun 26", "Jul 1"], fontsize=9)
ax1.set_yticks([1, 2, 3, 4, 5])
ax1.set_yticklabels([
    "Res_103\n(Conflict)",
    "Available\n(Post-Res_102)",
    "Res_102\n(:meets #2)",
    "Open Windows\n(Stage 1)",
    "Commitments\n(Res_101 / Outage)",
], fontsize=9, fontweight="bold", color="#1f2937")
ax1.grid(axis="x", linestyle="--", alpha=0.45, color="#9ca3af")
ax1.spines["top"].set_visible(False)
ax1.spines["right"].set_visible(False)

def draw_bar(ax, y, x1, x2, color, label, alpha=0.92):
    rect = patches.FancyBboxPatch(
        (x1, y - 0.28), x2 - x1, 0.56,
        boxstyle="round,pad=0.02,rounding_size=0.12",
        facecolor=color, edgecolor="#1f2937", linewidth=1.0, alpha=alpha
    )
    ax.add_patch(rect)
    ax.text((x1 + x2) / 2, y, label, ha="center", va="center",
            fontsize=8.5, fontweight="bold", color="white")

# Row 5: Initial commitments
draw_bar(ax1, 5, 10, 15, "#2b5c8f", "Res_101 [10, 15)")
draw_bar(ax1, 5, 18, 20, "#64748b", "HVAC [18, 20)")

# Row 4: Stage 1 open windows
draw_bar(ax1, 4, 1, 10, "#2e7d5b", "[1, 10)")
draw_bar(ax1, 4, 15, 18, "#2e7d5b", "[15, 18)")
draw_bar(ax1, 4, 20, 31, "#2e7d5b", "[20, 31)")

# Row 3: Res_102 (:meets Res_101 at day 15)
draw_bar(ax1, 3, 15, 18, "#1d70b8", "Res_102 [15, 18) -> Valid ($720)")
ax1.axvline(15.0, color="#1e40af", linestyle="--", linewidth=1.3, zorder=4)
ax1.text(15.0, 2.55, "Seam: :meets (zero gap/overlap)",
         ha="center", va="top", fontsize=8.5, style="italic", color="#1e3a8a")

# Row 2: Post-Res_102 available
draw_bar(ax1, 2, 1, 10, "#3b946f", "[1, 10)")
draw_bar(ax1, 2, 20, 31, "#3b946f", "[20, 31)")

# Row 1: Res_103 Conflict (:overlaps Res_101 on Jun 14)
draw_bar(ax1, 1, 14, 17, "#b91c1c", "Res_103 [14, 17) -> Violation")
conflict_band = patches.Rectangle((14, 0.65), 1.0, 4.7,
                                  facecolor="#dc2626", alpha=0.13,
                                  edgecolor="#b91c1c", linestyle=":", linewidth=1.2)
ax1.add_patch(conflict_band)
ax1.text(14.5, 0.40, "Witness: d = 2026-06-14",
         ha="center", va="bottom", fontsize=8.5, fontweight="bold", color="#991b1b")

# ------------------------------------------------------------------------------
# Panel B (Right): Compact 10-Node Causal Provenance DAG (#1..#10)
# ------------------------------------------------------------------------------
ax2.set_title("B. Compact Causal Provenance DAG (10 Unique Tokens)",
              fontsize=11.5, fontweight="bold", color="#374151", pad=12)
ax2.set_xlim(0.0, 10.0)
ax2.set_ylim(0.1, 6.8)
ax2.axis("off")

nodes = {
    1:  (5.0, 6.2, "#1 JuneHorizon\n[06-01, 07-01)", "#2b5c8f"),
    2:  (2.2, 5.1, "#2 Res_101\n[06-10, 06-15)", "#3b76b0"),
    3:  (7.8, 5.1, "#3 HVAC_Outage\n[06-18, 06-20)", "#64748b"),
    4:  (5.0, 4.1, "#4 civic_union\nUnavail Blocks", "#0f766e"),
    5:  (2.5, 3.0, "#5 civic_diff\nOpen Windows (3)", "#2e7d5b"),
    6:  (7.5, 3.0, "#6 Res_102\n[06-15, 06-18)", "#1d70b8"),
    7:  (5.0, 2.0, "#7 FOL.evaluate\nValid (Res_102 ⊆ Open)", "#15803d"),
    8:  (2.5, 1.1, "#8 civic_diff\nPost-Res_102 Open (2)", "#2e7d5b"),
    9:  (7.5, 1.1, "#9 Res_103\n[06-14, 06-17)", "#c2410c"),
    10: (5.0, 0.42, "#10 FOL.evaluate -> Violation (d = 2026-06-14)", "#b91c1c"),
}

edges = [
    (1, 2), (1, 3), (2, 4), (3, 4),
    (1, 5), (4, 5), (5, 6),
    (6, 7), (5, 7),
    (7, 8), (5, 8), (8, 9),
    (9, 10), (8, 10),
]

for u, v in edges:
    x1, y1, _, _ = nodes[u]
    x2, y2, _, _ = nodes[v]
    ax2.annotate(
        "", xy=(x2, y2), xytext=(x1, y1),
        arrowprops=dict(arrowstyle="-|>", color="#6b7280", lw=1.2, shrinkA=14, shrinkB=14, alpha=0.75),
        zorder=1
    )

for nid, (x, y, lbl, col) in nodes.items():
    w = 8.4 if nid == 10 else 4.1
    h = 0.44 if nid == 10 else 0.64
    box = patches.FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle="round,pad=0.04,rounding_size=0.14",
        facecolor=col, edgecolor="white", linewidth=1.3, zorder=3
    )
    ax2.add_patch(box)
    ax2.text(x, y, lbl, ha="center", va="center",
             fontsize=8.2, fontweight="bold", color="white", zorder=4)

plt.tight_layout(rect=[0, 0, 1, 0.94])
out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "interval_scheduling_showcase.png")
plt.savefig(out_path, dpi=200)
print(f"Saved {out_path}")
