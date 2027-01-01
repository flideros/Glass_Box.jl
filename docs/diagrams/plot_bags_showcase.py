import os
import matplotlib.pyplot as plt
import matplotlib.patches as patches

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

def draw_box(ax, x, y, w, h, title, body, bg, border, title_col="white", body_col="#f8fafc"):
    box = patches.FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle="round,pad=0.02,rounding_size=0.10",
        facecolor=bg, edgecolor=border, linewidth=1.3, zorder=3
    )
    ax.add_patch(box)
    ax.text(x, y + h * 0.21, title, ha="center", va="center",
            fontsize=8.6, fontweight="bold", color=title_col, zorder=4)
    ax.text(x, y - h * 0.22, body, ha="center", va="center",
            fontsize=7.3, color=body_col, zorder=4)

def main():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11.5, 4.8), dpi=200)
    fig.patch.set_facecolor("white")
    fig.suptitle("Glass_Box.jl — Bags.jl Resource Runway & Petri-Net Causal Ledger",
                 fontsize=12.5, fontweight="bold", color="#1f2937", y=0.97)

    # Panel A: Closet Stock vs 14-Night Forecast Demand
    skus = ["shampoo", "coffee_pod", "bath_towel"]
    stock = [15.0, 42.0, 40.0]
    demand_14 = [7.0, 140 / 3, 35.0]  # 7.0, 46.67, 35.0
    y_pos = [0, 1, 2]

    ax1.barh([y + 0.17 for y in y_pos], stock, height=0.32, color="#047857", label="Closet Stock (Int)")
    bars_d = ax1.barh([y - 0.17 for y in y_pos], demand_14, height=0.32, color="#2563eb", label="14-Night Demand (ℚ)")
    bars_d[1].set_color("#dc2626")  # Highlight coffee_pod shortfall

    ax1.set_yticks(y_pos)
    ax1.set_yticklabels(["shampoo\n(rate 1//2)", "coffee_pod\n(rate 10//3)", "bath_towel\n(rate 5//2)"],
                        fontsize=8.5, fontweight="bold", color="#1f2937")
    ax1.set_xlim(0, 56)
    ax1.set_xlabel("Quantity (Units)", fontsize=8.5, color="#374151")
    ax1.set_title("A. Inn Consumables: Stock vs. 14-Night Demand", fontsize=10, fontweight="bold", color="#1f2937")
    ax1.grid(axis="x", linestyle="--", alpha=0.4)
    ax1.legend(loc="lower right", fontsize=7.8)

    ax1.text(47.3, 0.83, "46.7 > 42\nFOL Violation!", color="#b91c1c", fontsize=7.5, fontweight="bold", va="center")
    ax1.text(40.7, 2.17, "40", color="#065f46", fontsize=7.8, fontweight="bold", va="center")
    ax1.text(15.7, 0.17, "15", color="#065f46", fontsize=7.8, fontweight="bold", va="center")

    # Panel B: Petri-Net Room Turnover & 3-Token Causal DAG
    ax2.set_xlim(0, 10)
    ax2.set_ylim(0, 6)
    ax2.axis("off")
    ax2.set_title("B. Petri-Net Room Turnover & Causal DAG", fontsize=10, fontweight="bold", color="#1f2937")

    draw_box(ax2, 5.0, 4.95, 8.8, 1.15,
             "Token #1 [Valid | Step 1] — civic_bag",
             "⦃dirty_room↦1, clean_towel↦4, coffee_pod↦2⦄",
             bg="#047857", border="#064e3b")

    draw_box(ax2, 5.0, 2.95, 8.8, 1.15,
             "Token #2 [Valid | Step 2] — fire_transition (Room 101 Ready)",
             "(Stock \\ Pre) + Post = ⦃ready_room↦1, soiled_towel↦4⦄",
             bg="#1d4ed8", border="#1e3a8a")

    draw_box(ax2, 5.0, 0.95, 8.8, 1.15,
             "Token #3 [Violation | Step 3] — Duplicate Turnover Blocked",
             "Insufficient resource 'clean_towel': required 4, available 0",
             bg="#b91c1c", border="#7f1d1d")

    for (y1, y2, col) in [(4.35, 3.55, "#1d4ed8"), (2.35, 1.55, "#b91c1c")]:
        ax2.annotate("", xy=(5.0, y2), xytext=(5.0, y1),
                     arrowprops=dict(arrowstyle="-|>", color=col, lw=1.6), zorder=5)

    plt.tight_layout(rect=[0, 0, 1, 0.93])
    out_path = os.path.join(OUT_DIR, "bags_showcase.png")
    plt.savefig(out_path, dpi=200)
    plt.close(fig)
    print(f"Saved {out_path}")

if __name__ == "__main__":
    main()
