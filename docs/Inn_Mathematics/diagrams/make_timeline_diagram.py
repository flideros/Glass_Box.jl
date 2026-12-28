import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(13.5, 9.5), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.5, "Timeline Chiseling & Set-Intersection Availability", ha="center", va="center",
        fontsize=16, fontweight="bold", color="#1a2530")
ax.text(50, 93.3, "Piecewise-Constant Sheaf Dynamics over Half-Open Intervals [s, e)  |  U_R = {R101, R102, R103}",
        ha="center", va="center", fontsize=10, color="#4a5568")

# Helper: Stage Band
def draw_stage(y, h, title, subtitle, bg="#f8fafc", border="#cbd5e0"):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.2",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.6, title, ha="left", va="top",
            fontsize=9.5, fontweight="bold", color="#1a202c", zorder=2)
    ax.text(96.5, y + h - 1.6, subtitle, ha="right", va="top",
            fontsize=8.2, style="italic", color="#4a5568", zorder=2)

# Helper: Half-Open Timeline Slice Block
def draw_slice(t_start, t_end, y, h, avail_str, booked_str, ooo_str="∅",
               fill="#ffffff", border="#2f855a", highlight=False):
    # Map horizon [1, 31) onto x-range [5, 95] (width = 90 -> 3.0 units per day)
    x1 = 5.0 + (t_start - 1) * 3.0
    x2 = 5.0 + (t_end - 1) * 3.0
    w = x2 - x1 - 0.35

    lw = 2.2 if highlight else 1.4
    box = FancyBboxPatch((x1 + 0.17, y), w, h, boxstyle="round,pad=0.15,rounding_size=0.8",
                         facecolor=fill, edgecolor=border, linewidth=lw, zorder=3)
    ax.add_patch(box)

    # Interval header [s, e)
    ax.text(x1 + w/2 + 0.17, y + h - 1.5, f"[{t_start}, {t_end})", ha="center", va="top",
            fontsize=8.8, fontweight="bold", color=border, zorder=4)

    # Partition cells inside slice
    body = f"A: {avail_str}\nB: {booked_str}\nO: {ooo_str}"
    ax.text(x1 + w/2 + 0.17, y + h*0.40, body, ha="center", va="center",
            fontsize=7.6, family="monospace", color="#1a202c", zorder=4)

# Helper: Transition Arrow between Stages
def draw_step_arrow(y_top, y_bot, label):
    ax.annotate("", xy=(50, y_bot), xytext=(50, y_top),
                arrowprops=dict(arrowstyle="-|>", color="#2b6cb0", lw=1.6, mutation_scale=14),
                zorder=5)
    ax.text(50, (y_top + y_bot)/2, label, ha="center", va="center",
            fontsize=8.0, fontweight="bold", color="#1a365d",
            bbox=dict(boxstyle="round,pad=0.25", facecolor="#ebf8ff", edgecolor="#63b3ed", lw=1.0),
            zorder=6)

# ---------------------------------------------------------
# STAGE 1: Initial Certified Horizon [1, 31)
# ---------------------------------------------------------
draw_stage(73.5, 16.5, "1. Initial Certified Horizon", "1 Elementary Slice  |  A(t) ⊔ B(t) ⊔ O(t) = U_R",
           bg="#f7fafc", border="#a0aec0")
draw_slice(1, 31, 75.0, 11.2, "{R101, R102, R103}", "∅", "∅", fill="#ffffff", border="#4a5568")

draw_step_arrow(73.0, 68.0, "Morphism 1: Book {R101} across 5-day window [10, 15)  (A ⇒ B)")

# ---------------------------------------------------------
# STAGE 2: First Chisel Cut at [10, 15)
# ---------------------------------------------------------
draw_stage(51.0, 16.5, "2. Boundary Refinement at t = 10 and t = 15", "3 Disjoint Slices  |  1-Day Conflict [12, 13) Already Excluded!",
           bg="#f0fff4", border="#68d391")
draw_slice(1,  10, 52.5, 11.2, "{R101, R102, R103}", "∅", fill="#ffffff", border="#2f855a")
draw_slice(10, 15, 52.5, 11.2, "{R102, R103}", "{R101}", fill="#e6fffa", border="#2b6cb0", highlight=True)
draw_slice(15, 31, 52.5, 11.2, "{R101, R102, R103}", "∅", fill="#ffffff", border="#2f855a")

draw_step_arrow(50.5, 45.5, "Morphism 2: Book {R102} across [13, 20)  &  Maintenance {R103} across [18, 24)")

# ---------------------------------------------------------
# STAGE 3: Multi-Event Refinement Across Horizon
# ---------------------------------------------------------
draw_stage(28.5, 16.5, "3. Multi-Event Partition Refinement", "6 Elementary Slices  |  Back-to-Back Boundaries Meet Cleanly",
           bg="#fffaf0", border="#f6ad55")
draw_slice(1,  10, 30.0, 11.2, "{R101, R102, R103}", "∅", "∅", fill="#ffffff", border="#2f855a")
draw_slice(10, 13, 30.0, 11.2, "{R102, R103}", "{R101}", "∅", fill="#ffffff", border="#2b6cb0")
draw_slice(13, 15, 30.0, 11.2, "{R103}", "{R101, R102}", "∅", fill="#ffffff", border="#2b6cb0")
draw_slice(15, 18, 30.0, 11.2, "{R101, R103}", "{R102}", "∅", fill="#ffffff", border="#2b6cb0")
draw_slice(18, 20, 30.0, 11.2, "{R101}", "{R102}", "{R103}", fill="#fff5f5", border="#c53030")
draw_slice(20, 31, 30.0, 11.2, "{R101, R102}", "∅", "{R103} [20,24)", fill="#ffffff", border="#4a5568")

draw_step_arrow(28.0, 23.0, "Query: available_across(Σ, [14, 19))  →  Set Intersection ⋂ A(I_k)")

# ---------------------------------------------------------
# STAGE 4: Algebraic Availability Query via Set Intersection
# ---------------------------------------------------------
draw_stage(3.0, 19.5, "4. Multi-Day Availability Discovery via Set Intersection (Zero Loops / Zero SQL)",
           "Overlapping Slices: [13, 15), [15, 18), [18, 20)", bg="#ebf8ff", border="#4299e1")

# Query bracket highlight bar
qx1 = 5.0 + (14 - 1) * 3.0
qx2 = 5.0 + (19 - 1) * 3.0
qbar = FancyBboxPatch((qx1, 15.8), qx2 - qx1, 3.0, boxstyle="round,pad=0.1,rounding_size=0.5",
                      facecolor="#bee3f8", edgecolor="#2b6cb0", linewidth=1.4, zorder=3)
ax.add_patch(qbar)
ax.text((qx1 + qx2)/2, 17.3, "Requested Stay Window: [14, 19)", ha="center", va="center",
        fontsize=8.3, fontweight="bold", color="#1a365d", zorder=4)

formula_text = (
    "available_across([14, 19))  =  A([13, 15))  ∩  A([15, 18))  ∩  A([18, 20))\n"
    "                            =  {R103}     ∩  {R101, R103}  ∩  {R101}     =   ∅   (No single room free all 5 days)\n"
    "Whereas available_across([15, 18))  =  {R101, R103}   (R102 excluded automatically by set intersection)"
)
ax.text(50, 9.2, formula_text, ha="center", va="center",
        fontsize=8.3, family="monospace", color="#1a202c",
        bbox=dict(boxstyle="round,pad=0.4", facecolor="#ffffff", edgecolor="#90cdf4", lw=1.0),
        zorder=4)

out_path = pathlib.Path(__file__).resolve().parent / "timeline_chiseling.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
