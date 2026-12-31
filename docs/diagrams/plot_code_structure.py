import os
import matplotlib.pyplot as plt
import matplotlib.patches as patches

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

def draw_node(ax, x, y, w, h, title, body="", bg="#1e293b", border="#0f172a",
              title_col="white", body_col="#f8fafc", ls="-", title_fs=9.0, body_fs=7.5):
    box = patches.FancyBboxPatch(
        (x - w / 2, y - h / 2), w, h,
        boxstyle="round,pad=0.02,rounding_size=0.10",
        facecolor=bg, edgecolor=border, linestyle=ls, linewidth=1.3, zorder=3
    )
    ax.add_patch(box)
    if body:
        ax.text(x, y + h * 0.21, title, ha="center", va="center",
                fontsize=title_fs, fontweight="bold", color=title_col, zorder=4)
        ax.text(x, y - h * 0.23, body, ha="center", va="center",
                fontsize=body_fs, color=body_col, zorder=4)
    else:
        ax.text(x, y, title, ha="center", va="center",
                fontsize=title_fs, fontweight="bold", color=title_col, zorder=4)

def draw_arrow(ax, x1, y1, x2, y2, label="", color="#4b5563", rad=0.0, ls="-", lx=None, ly=None):
    ax.annotate(
        "", xy=(x2, y2), xytext=(x1, y1),
        arrowprops=dict(arrowstyle="-|>", color=color, lw=1.35, linestyle=ls,
                        connectionstyle=f"arc3,rad={rad}", shrinkA=3, shrinkB=3),
        zorder=5
    )
    if label:
        mx = lx if lx is not None else (x1 + x2) / 2
        my = ly if ly is not None else (y1 + y2) / 2
        ax.text(mx, my, label, ha="center", va="center", fontsize=7.4,
                color=color, fontweight="bold",
                bbox=dict(boxstyle="round,pad=0.16", facecolor="white", edgecolor=color, lw=0.7, alpha=0.95),
                zorder=6)

# ==============================================================================
# Diagram 1: Module Dependency Map -> docs/diagrams/module_dependency_map.png
# ==============================================================================
def plot_module_dependencies():
    fig, ax = plt.subplots(figsize=(10.5, 8.2), dpi=200)
    fig.patch.set_facecolor("white")
    ax.set_title("Glass_Box.jl — Source File Layout & Module Dependency Map (src/)",
                 fontsize=13, fontweight="bold", color="#1f2937", pad=12)
    ax.set_xlim(0, 10.6)
    ax.set_ylim(0, 8.6)
    ax.axis("off")

    draw_node(ax, 5.0, 8.05, 8.5, 0.68,
              "src/Glass_Box.jl  (Top-Level Module Wrapper)",
              "Orchestrates include(...) order & re-exports Phase 1 + Phase 2",
              bg="#1e293b", border="#0f172a")

    # Phase 2 Container
    p2_rect = patches.FancyBboxPatch((0.55, 4.55), 8.9, 2.75,
        boxstyle="round,pad=0.03,rounding_size=0.12",
        facecolor="#eff6ff", edgecolor="#3b82f6", linewidth=1.3, zorder=1)
    ax.add_patch(p2_rect)
    ax.text(0.75, 7.10, "src/fill/  (Phase 2: Structural Fill)",
            ha="left", va="center", fontsize=9.0, fontweight="bold", color="#1d4ed8")

    draw_node(ax, 5.0, 6.32, 8.5, 0.78,
              "Planned:  Bags.jl  |  OrderAndQuotient.jl  |  Algebra.jl  |  Categories.jl  |  Composition.jl",
              "Upcoming courses: CivicBag{T}, Poset/Lattice, QuotientSet, Monoid..Field, Functor, PiecewiseSheaf",
              bg="#dbeafe", border="#3b82f6", title_col="#1e3a8a", body_col="#1e40af", ls="--", title_fs=8.1)

    draw_node(ax, 5.0, 5.15, 8.5, 0.88,
              "src/fill/Interval.jl  [Live — 96 / 96 Tests]",
              "DomainTopologyTrait, AbstractCivicInterval{T}, IntervalSet{T}, IntervalBox{N,T}, Allen 13×13",
              bg="#1d4ed8", border="#1e3a8a")

    # Phase 1 Container (3 domain modules on top row, Provenance.jl foundation below)
    p1_rect = patches.FancyBboxPatch((0.55, 0.25), 8.9, 3.45,
        boxstyle="round,pad=0.03,rounding_size=0.12",
        facecolor="#ecfdf5", edgecolor="#10b981", linewidth=1.3, zorder=1)
    ax.add_patch(p1_rect)
    ax.text(0.75, 3.50, "src/subgrade/  (Phase 1: Frozen v0.1.0 Foundation)",
            ha="left", va="center", fontsize=9.0, fontweight="bold", color="#065f46")

    draw_node(ax, 2.05, 2.75, 2.65, 0.82, "CivicSet.jl",
              "AbstractCivicSet{T}\nIsFinite, == / hash", bg="#047857", border="#064e3b")
    draw_node(ax, 5.00, 2.75, 2.75, 0.82, "CivicFiber.jl",
              "AbstractCivicFiber{B,V}\nIndexed / Dict / Constant", bg="#047857", border="#064e3b")
    draw_node(ax, 7.95, 2.75, 2.65, 0.82, "FOL.jl",
              "Two-Valued FOL AST\n∀ / ∃ / ∃!, Witnesses", bg="#047857", border="#064e3b")

    draw_node(ax, 5.0, 1.62, 8.5, 0.74,
              "src/subgrade/Provenance.jl  [Zero Internal Deps]",
              "ActiveLedger, NullLedger, ProvenanceToken, Valid / Warning / Violation, NDJSON",
              bg="#065f46", border="#022c22")

    draw_node(ax, 5.0, 0.65, 8.5, 0.56,
              "Verification:  test/runtests.jl (304/304)  |  sandbox/*_showcase.jl  |  sandbox/*_stress_test.jl",
              "", bg="#064e3b", border="#022c22", title_fs=7.9)

    # Arrows
    draw_arrow(ax, 2.05, 4.70, 2.05, 3.18, "subtypes", color="#1d4ed8", lx=2.05, ly=4.12)
    draw_arrow(ax, 5.00, 4.70, 5.00, 3.18, "base domain", color="#1d4ed8", lx=5.00, ly=4.12)
    draw_arrow(ax, 7.95, 4.70, 7.95, 3.18, "allen_compose", color="#1d4ed8", lx=7.95, ly=4.12)
    draw_arrow(ax, 9.25, 5.15, 9.25, 1.62, "CivicResult", color="#1d4ed8", rad=-0.22, lx=9.85, ly=3.85)

    draw_arrow(ax, 2.05, 2.33, 3.2, 2.00, "", color="#047857")
    draw_arrow(ax, 5.00, 2.33, 5.0, 2.00, "", color="#047857")
    draw_arrow(ax, 7.95, 2.33, 6.8, 2.00, "", color="#047857")

    plt.tight_layout()
    path = os.path.join(OUT_DIR, "module_dependency_map.png")
    plt.savefig(path, dpi=200)
    plt.close(fig)
    print(f"Saved {path}")

# ==============================================================================
# Diagram 2: AbstractCivicSet{T} Generic Type Hierarchy -> docs/diagrams/civicset_type_hierarchy.png
# ==============================================================================
def plot_set_type_hierarchy():
    fig, ax = plt.subplots(figsize=(11.0, 8.2), dpi=200)
    fig.patch.set_facecolor("white")
    ax.set_title("Glass_Box.jl — Generic Type Hierarchy (<: AbstractCivicSet{T})",
                 fontsize=13, fontweight="bold", color="#1f2937", pad=12)
    ax.set_xlim(0, 10.8)
    ax.set_ylim(0, 8.6)
    ax.axis("off")

    draw_node(ax, 5.3, 8.05, 6.8, 0.68,
              "abstract type AbstractCivicSet{T}",
              "Unified interface: in, isempty, ==, hash, IsFinite, IsCountable",
              bg="#065f46", border="#022c22")

    ax.plot([2.1, 7.6], [7.42, 7.42], color="#374151", lw=1.4, zorder=2)
    ax.plot([5.3, 5.3], [7.42, 7.70], color="#374151", lw=1.4, zorder=2)
    ax.annotate("", xy=(2.1, 7.05), xytext=(2.1, 7.42),
                arrowprops=dict(arrowstyle="-|>", color="#047857", lw=1.4), zorder=2)
    ax.annotate("", xy=(7.6, 7.05), xytext=(7.6, 7.42),
                arrowprops=dict(arrowstyle="-|>", color="#1d4ed8", lw=1.4), zorder=2)

    ax.text(2.1, 6.85, "Phase 1 Generic Sets (CivicSet.jl)",
            ha="center", va="center", fontsize=8.8, fontweight="bold", color="#065f46")

    p1_types = [
        (2.1, 6.10, "FiniteCivicSet{T}", "Explicit Set{T} (FiniteTrait)"),
        (2.1, 5.15, "BitCivicSet", "Dense 1..N BitSet (FiniteTrait)"),
        (2.1, 4.20, "PredicateSet{T}", "f(x)::Bool characteristic (InfiniteTrait)"),
        (2.1, 3.25, "InfiniteGeneratorSet{T}", "Lazy step sequence (InfiniteTrait)"),
        (2.1, 2.30, "CompositeCivicSet{T}", "Lazy Union / Intersect / Diff DAG"),
    ]
    ax.plot([0.25, 0.25], [2.30, 6.65], color="#059669", lw=1.2, zorder=2)
    for (x, y, t, b) in p1_types:
        ax.plot([0.25, x - 1.75], [y, y], color="#059669", lw=1.2, zorder=2)
        draw_node(ax, x, y, 3.5, 0.68, t, b, bg="#047857", border="#064e3b", title_fs=8.4, body_fs=7.1)

    ax.text(7.6, 6.85, "Phase 2 Generic Fill Types (Interval.jl & Planned)",
            ha="center", va="center", fontsize=8.8, fontweight="bold", color="#1d4ed8")

    draw_node(ax, 7.6, 6.10, 5.1, 0.72,
              "abstract type AbstractCivicInterval{T}",
              "Dispatches on DomainTopologyTrait (Discrete vs Dense)",
              bg="#1e40af", border="#1e3a8a", title_fs=8.4, body_fs=7.1)

    ax.plot([7.6, 7.6], [3.10, 5.73], color="#2563eb", lw=1.3, zorder=2)
    iv_rows = [
        (5.05, ("HalfOpenInterval{T}", "[s, e) primary slice"), ("ClosedInterval{T}", "[s, e] tolerance")),
        (4.10, ("OpenInterval{T}", "(s, e) strict interior"), ("LeftOpenInterval{T}", "(s, e] lookback")),
        (3.15, ("LeftRayInterval{T}", "(-∞, e] (InfiniteTrait)"), ("RightRayInterval{T}", "[s, +∞) (InfiniteTrait)")),
    ]
    for (y, (lt, lb), (rt, rb)) in iv_rows:
        ax.plot([6.25, 8.95], [y, y], color="#2563eb", lw=1.2, zorder=2)
        draw_node(ax, 6.25, y, 2.55, 0.68, lt, lb, bg="#2563eb", border="#1e3a8a", title_fs=7.9, body_fs=6.8)
        draw_node(ax, 8.95, y, 2.55, 0.68, rt, rb, bg="#2563eb", border="#1e3a8a", title_fs=7.9, body_fs=6.8)

    ax.plot([10.42, 10.42], [1.05, 7.42], color="#1d4ed8", lw=1.2, zorder=2)
    ax.plot([7.6, 10.42], [7.42, 7.42], color="#1d4ed8", lw=1.2, zorder=2)

    ax.plot([10.15, 10.42], [2.05, 2.05], color="#1d4ed8", lw=1.2, zorder=2)
    draw_node(ax, 7.6, 2.05, 5.1, 0.68,
              "IntervalSet{T}  &  IntervalBox{N, T}",
              "Canonical sorted disjoint union & N-D hyperrectangle",
              bg="#1d4ed8", border="#1e3a8a", title_fs=8.3, body_fs=7.0)

    ax.plot([10.15, 10.42], [1.05, 1.05], color="#3b82f6", lw=1.2, linestyle="--", zorder=2)
    draw_node(ax, 7.6, 1.05, 5.1, 0.68,
              "CivicBag{T}  &  QuotientSet{T, Q}  [Upcoming]",
              "Multisets (Bags.jl) & Equivalence Classes (OrderAndQuotient.jl)",
              bg="#dbeafe", border="#3b82f6", title_col="#1e3a8a", body_col="#1e40af",
              ls="--", title_fs=8.2, body_fs=6.9)

    plt.tight_layout()
    path = os.path.join(OUT_DIR, "civicset_type_hierarchy.png")
    plt.savefig(path, dpi=200)
    plt.close(fig)
    print(f"Saved {path}")

if __name__ == "__main__":
    plot_module_dependencies()
    plot_set_type_hierarchy()
