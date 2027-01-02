import os
import math
import matplotlib.pyplot as plt
import matplotlib.patches as patches

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

def draw_pill(ax, x, y, w, h, title, sub="", state="live_p2", tfs=7.6, sfs=6.1):
    styles = {
        "subgrade": ("#065f46", "#022c22", "white", "#d1fae5", "-"),
        "live_p2":  ("#1d4ed8", "#1e3a8a", "white", "#dbeafe", "-"),
        "plan_p2":  ("#eff6ff", "#3b82f6", "#1e3a8a", "#1e40af", "--"),
        "p3":       ("#fef3c7", "#d97706", "#78350f", "#92400e", "-."),
        "p4":       ("#f3e8ff", "#7e22ce", "#581c87", "#6b21a8", "--"),
        "p5":       ("#f1f5f9", "#475569", "#0f172a", "#334155", ":"),
    }
    bg, border, tcol, scol, ls = styles[state]
    box = patches.FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle="round,pad=0.02,rounding_size=0.11",
        facecolor=bg, edgecolor=border, linestyle=ls, linewidth=1.35, zorder=4
    )
    ax.add_patch(box)
    if sub:
        ax.text(x, y + h * 0.21, title, ha="center", va="center",
                fontsize=tfs, fontweight="bold", color=tcol, zorder=5)
        ax.text(x, y - h * 0.22, sub, ha="center", va="center",
                fontsize=sfs, color=scol, zorder=5)
    else:
        ax.text(x, y, title, ha="center", va="center",
                fontsize=tfs, fontweight="bold", color=tcol, zorder=5)

def plot_axiom_graph():
    fig, ax = plt.subplots(figsize=(13.6, 12.2), dpi=200)
    fig.patch.set_facecolor("white")
    ax.set_title("Glass_Box.jl — Five-Layer Concentric Kernel & F-Algebra Architecture",
                 fontsize=13.5, fontweight="bold", color="#1f2937", pad=12)
    ax.set_xlim(-8.6, 8.6)
    ax.set_ylim(-7.8, 8.3)
    ax.set_aspect("equal")
    ax.axis("off")

    # Concentric Rings (Outer -> Inner)
    rings = [
        (7.35, "#f8fafc", "#64748b", ":",  1.4),  # Phase 5: Boundaries & Chaos
        (6.05, "#faf5ff", "#9333ea", "--", 1.4),  # Phase 4: Domain F-Algebras
        (4.75, "#fffbeb", "#d97706", "-.", 2.2),  # Phase 3: Reinforcement Ring (wraps P1 & P2)
        (3.55, "#eff6ff", "#60a5fa", "--", 1.3),  # Phase 2: Structural Fill
        (2.05, "#ecfdf5", "#059669", "-",  2.5),  # Phase 1: Provenance Bus Ring
    ]
    for r, fc, ec, ls, lw in rings:
        ax.add_patch(patches.Circle((0, 0), r, facecolor=fc, edgecolor=ec, linestyle=ls, linewidth=lw, zorder=1))

    # Ring Band Banners
    ax.text(0, 1.72, "PROVENANCE BUS\nActiveLedger • Valid / Warning / Violation",
            ha="center", va="center", fontsize=6.4, fontweight="bold", color="#065f46", zorder=3)
    ax.text(0, -1.72, "Proof-Gated Perimeter",
            ha="center", va="center", fontsize=6.2, style="italic", color="#065f46", zorder=3)

    ax.text(0, 4.46, "PHASE 3: REINFORCEMENT RING — ASTs • Deterministic cata Folds • Provenance Polynomials",
            ha="center", va="center", fontsize=6.9, fontweight="bold", color="#92400e",
            bbox=dict(boxstyle="round,pad=0.14", facecolor="#fef3c7", edgecolor="#d97706", lw=0.8), zorder=5)

    # Core: Phase 1 Subgrade
    draw_pill(ax, -0.72, 0.48, 1.32, 0.62, "CivicSet{T}", "ZFC + Traits", "subgrade", tfs=7.4, sfs=5.9)
    draw_pill(ax,  0.72, 0.48, 1.32, 0.62, "CivicFiber", "B → V Maps", "subgrade", tfs=7.4, sfs=5.9)
    draw_pill(ax,  0.00, -0.52, 2.05, 0.64, "Two-Valued FOL", "∀, ∃, ∃! & Witnesses", "subgrade", tfs=7.6, sfs=6.0)
    for (p1, p2) in [((-0.05, 0.48), (0.05, 0.48)), ((-0.60, 0.14), (-0.28, -0.18)), ((0.60, 0.14), (0.28, -0.18))]:
        ax.plot([p1[0], p2[0]], [p1[1], p2[1]], color="#064e3b", lw=1.2, zorder=3)

    # Ring 2: Phase 2 Structural Fill (All 6 Fine-Grained Modules)
    p2_nodes = [
        ( 90, "Interval.jl [Live]", "Order Topology, IntervalSet, 13×13", "live_p2"),
        ( 30, "Bags.jl [Live]", "CivicBag{T,M}, Lattice, Petri", "live_p2"),
        (-30, "Composition.jl", "PiecewiseSheaf, Pullback, Actions", "plan_p2"),
        (-90, "Algebra.jl", "Magma → Group → Ring → Field", "plan_p2"),
        (-150, "Categories.jl", "FiniteCategory, Functor, NatTrans", "plan_p2"),
        ( 150, "OrderAndQuotient.jl", "Equiv, QuotientSet, Poset, Lattice", "plan_p2"),
    ]
    for deg, title, sub, state in p2_nodes:
        rad = math.radians(deg)
        x_in, y_in = 2.05 * math.cos(rad), 2.05 * math.sin(rad)
        x_out, y_out = 3.35 * math.cos(rad), 3.35 * math.sin(rad)
        col = "#1d4ed8" if state == "live_p2" else "#3b82f6"
        ls = "-" if state == "live_p2" else "--"
        ax.annotate("", xy=(x_out, y_out), xytext=(x_in, y_in),
                    arrowprops=dict(arrowstyle="-|>", color=col, lw=1.3, linestyle=ls, shrinkA=2, shrinkB=20),
                    zorder=3)
        draw_pill(ax, x_out, y_out, 2.35, 0.64, title, sub, state, tfs=7.3, sfs=5.8)

    # Ring 4: Phase 4 Domain Algebras (F-Algebras: F(A) -> A)
    p4_nodes = [
        ( 60, "Inn F-Algebra (F(A)→A)", "Hospitality & Room Sheaves", "p4"),
        (  0, "Supply Chain F-Algebra", "BOM Bags & Petri Transitions", "p4"),
        (-60, "Clinical / Ops F-Algebra", "Shift Partitions & FOL Gates", "p4"),
        (180, "Custom Domain F-Algebras", "Textbook Models → Executable Code", "p4"),
    ]
    for deg, title, sub, state in p4_nodes:
        rad = math.radians(deg)
        x_r3, y_r3 = 4.75 * math.cos(rad), 4.75 * math.sin(rad)
        x_r4, y_r4 = 6.05 * math.cos(rad), 6.05 * math.sin(rad)
        ax.annotate("", xy=(x_r4, y_r4), xytext=(x_r3, y_r3),
                    arrowprops=dict(arrowstyle="-|>", color="#7e22ce", lw=1.25, linestyle="--", shrinkA=2, shrinkB=20),
                    zorder=3)
        draw_pill(ax, x_r4, y_r4, 2.55, 0.64, title, sub, state, tfs=7.3, sfs=5.8)

    # Ring 5: Phase 5 System Boundaries & Automated Chaos Harness
    p5_nodes = [
        (120, "UI & Boundary Gates", "Formula-Driven UI, Payments, DB", "p5"),
        (-120, "Chaos & Agent Harness", "Property Fuzzing & Witness Learning", "p5"),
    ]
    for deg, title, sub, state in p5_nodes:
        rad = math.radians(deg)
        x_r4, y_r4 = 6.05 * math.cos(rad), 6.05 * math.sin(rad)
        x_r5, y_r5 = 7.35 * math.cos(rad), 7.35 * math.sin(rad)
        ax.annotate("", xy=(x_r5, y_r5), xytext=(x_r4, y_r4),
                    arrowprops=dict(arrowstyle="-|>", color="#475569", lw=1.25, linestyle=":", shrinkA=2, shrinkB=20),
                    zorder=3)
        draw_pill(ax, x_r5, y_r5, 2.65, 0.64, title, sub, state, tfs=7.3, sfs=5.8)

    legend_handles = [
        patches.Patch(facecolor="#065f46", edgecolor="#022c22", label="Phase 1: Subgrade & Provenance Bus"),
        patches.Patch(facecolor="#1d4ed8", edgecolor="#1e3a8a", label="Phase 2: Structural Fill (Live)"),
        patches.Patch(facecolor="#eff6ff", edgecolor="#3b82f6", linestyle="--", label="Phase 2: Structural Fill (Planned)"),
        patches.Patch(facecolor="#fef3c7", edgecolor="#d97706", linestyle="-.", label="Phase 3: Reinforcement (cata Folds)"),
        patches.Patch(facecolor="#f3e8ff", edgecolor="#7e22ce", linestyle="--", label="Phase 4: Domain F-Algebras"),
        patches.Patch(facecolor="#f1f5f9", edgecolor="#475569", linestyle=":", label="Phase 5: Boundaries & Chaos Harness"),
    ]
    ax.legend(handles=legend_handles, loc="upper center", bbox_to_anchor=(0.5, 1.02),
              ncol=3, fontsize=7.0, framealpha=0.96)

    plt.tight_layout()
    out_path = os.path.join(OUT_DIR, "axiom_dependency_graph.png")
    plt.savefig(out_path, dpi=200)
    plt.close(fig)
    print(f"Saved {out_path}")

if __name__ == "__main__":
    plot_axiom_graph()
