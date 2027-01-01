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

    p2_rect = patches.FancyBboxPatch((0.55, 4.55), 8.9, 2.75,
        boxstyle="round,pad=0.03,rounding_size=0.12",
        facecolor="#eff6ff", edgecolor="#3b82f6", linewidth=1.3, zorder=1)
    ax.add_patch(p2_rect)
    ax.text(0.75, 7.10, "src/fill/  (Phase 2: Structural Fill)",
            ha="left", va="center", fontsize=9.0, fontweight="bold", color="#1d4ed8")

    draw_node(ax, 5.0, 6.32, 8.5, 0.78,
              "Planned:  OrderAndQuotient.jl  |  Algebra.jl  |  Categories.jl  |  Composition.jl",
              "Upcoming courses: Poset/Lattice, QuotientSet, Monoid..Field, Functor, PiecewiseSheaf",
              bg="#dbeafe", border="#3b82f6", title_col="#1e3a8a", body_col="#1e40af", ls="--", title_fs=8.1)

    draw_node(ax, 5.0, 5.15, 8.5, 0.88,
              "src/fill/Interval.jl  &  src/fill/Bags.jl  [Live — 167 Fill Tests]",
              "AbstractCivicInterval{T}, IntervalSet, Allen 13×13  |  AbstractCivicBag{T,M}, CivicBag, Petri",
              bg="#1d4ed8", border="#1e3a8a")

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
              "Verification:  test/runtests.jl (375/375)  |  sandbox/*_showcase.jl  |  sandbox/*_stress_test.jl",
              "", bg="#064e3b", border="#022c22", title_fs=7.9)

    draw_arrow(ax, 2.05, 4.70, 2.05, 3.18, "subtypes / supp", color="#1d4ed8", lx=2.05, ly=4.12)
    draw_arrow(ax, 5.00, 4.70, 5.00, 3.18, "fibers / counts", color="#1d4ed8", lx=5.00, ly=4.12)
    draw_arrow(ax, 7.95, 4.70, 7.95, 3.18, "allen / FOL laws", color="#1d4ed8", lx=7.95, ly=4.12)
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
# Diagram 2: Generic Type Hierarchy -> docs/diagrams/civicset_type_hierarchy.png
# ==============================================================================
def plot_set_type_hierarchy():
    fig, ax = plt.subplots(figsize=(12.6, 8.6), dpi=200)
    fig.patch.set_facecolor("white")
    ax.set_title("Glass_Box.jl — Generic Type Hierarchy (AbstractCivicBag{T, M} & AbstractCivicSet{T})",
                 fontsize=13, fontweight="bold", color="#1f2937", pad=12)
    ax.set_xlim(0, 12.8)
    ax.set_ylim(0, 9.2)
    ax.axis("off")

    # Peer Top-Level Roots (Left: AbstractCivicBag, Center-Right: AbstractCivicSet)
    draw_node(ax, 1.85, 8.65, 3.3, 0.68,
              "abstract type AbstractCivicBag{T, M}",
              "Multisets: support, multiplicity, ==, hash",
              bg="#1e3a8a", border="#172554", title_fs=8.1, body_fs=6.8)

    draw_node(ax, 8.25, 8.65, 6.8, 0.68,
              "abstract type AbstractCivicSet{T}",
              "Unified interface: in, isempty, ==, hash, IsFinite, IsCountable",
              bg="#065f46", border="#022c22")

    # Branching under AbstractCivicBag{T, M} (Left Column)
    ax.annotate("", xy=(1.85, 7.65), xytext=(1.85, 8.30),
                arrowprops=dict(arrowstyle="-|>", color="#1e3a8a", lw=1.4), zorder=2)

    # Branching under AbstractCivicSet{T} -> Center (Phase 1) & Right (Phase 2)
    ax.plot([5.85, 10.25], [8.02, 8.02], color="#374151", lw=1.4, zorder=2)
    ax.plot([8.25, 8.25], [8.02, 8.30], color="#374151", lw=1.4, zorder=2)
    ax.annotate("", xy=(5.85, 7.65), xytext=(5.85, 8.02),
                arrowprops=dict(arrowstyle="-|>", color="#047857", lw=1.4), zorder=2)
    ax.annotate("", xy=(10.25, 7.65), xytext=(10.25, 8.02),
                arrowprops=dict(arrowstyle="-|>", color="#1d4ed8", lw=1.4), zorder=2)

    # Left Column: Phase 2 Bags (Bags.jl [Live])
    ax.text(1.85, 7.45, "Phase 2 Bags (Bags.jl [Live])",
            ha="center", va="center", fontsize=8.7, fontweight="bold", color="#1e3a8a")

    draw_node(ax, 1.85, 6.70, 3.1, 0.72,
              "CivicBag{T, M}  [Live]",
              "Sparse Dict{T, M} + zero eviction",
              bg="#1e3a8a", border="#172554", title_fs=8.1, body_fs=6.8)

    draw_node(ax, 1.85, 5.65, 3.1, 0.72,
              "BagMultiplicityFiber{T, M}",
              "<: AbstractCivicFiber{T, M} (FOL)",
              bg="#312e81", border="#1e1b4b", title_fs=7.9, body_fs=6.7)

    draw_arrow(ax, 1.85, 6.32, 1.85, 6.02, "", color="#312e81")

    # Center Column: Phase 1 Generic Sets (CivicSet.jl)
    ax.text(5.85, 7.45, "Phase 1 Sets (CivicSet.jl)",
            ha="center", va="center", fontsize=8.7, fontweight="bold", color="#065f46")

    p1_types = [
        (5.85, 6.70, "FiniteCivicSet{T}", "Explicit Set{T} (FiniteTrait)"),
        (5.85, 5.75, "BitCivicSet", "Dense 1..N BitSet (FiniteTrait)"),
        (5.85, 4.80, "PredicateSet{T}", "f(x)::Bool characteristic (InfiniteTrait)"),
        (5.85, 3.85, "InfiniteGeneratorSet{T}", "Lazy step sequence (InfiniteTrait)"),
        (5.85, 2.90, "CompositeCivicSet{T}", "Lazy Union / Intersect / Diff DAG"),
    ]
    ax.plot([4.05, 4.05], [2.90, 7.25], color="#059669", lw=1.2, zorder=2)
    for (x, y, t, b) in p1_types:
        ax.plot([4.05, x - 1.65], [y, y], color="#059669", lw=1.2, zorder=2)
        draw_node(ax, x, y, 3.3, 0.68, t, b, bg="#047857", border="#064e3b", title_fs=8.3, body_fs=7.0)

    # Clean direct horizontal arrow from CivicBag{T, M} -> FiniteCivicSet{T}
    draw_arrow(ax, 3.42, 6.70, 4.18, 6.70, "supp(B)", color="#047857", lx=3.80, ly=7.02)

    # Right Column: Phase 2 Set Subtypes (Interval.jl & Planned)
    ax.text(10.25, 7.45, "Phase 2 Sets (Interval.jl & Planned)",
            ha="center", va="center", fontsize=8.7, fontweight="bold", color="#1d4ed8")

    draw_node(ax, 10.25, 6.70, 4.7, 0.72,
              "abstract type AbstractCivicInterval{T}",
              "Dispatches on DomainTopologyTrait (Discrete vs Dense)",
              bg="#1e40af", border="#1e3a8a", title_fs=8.1, body_fs=6.9)

    ax.plot([10.25, 10.25], [3.70, 6.33], color="#2563eb", lw=1.3, zorder=2)
    iv_rows = [
        (5.65, ("HalfOpenInterval{T}", "[s, e) primary slice"), ("ClosedInterval{T}", "[s, e] tolerance")),
        (4.70, ("OpenInterval{T}", "(s, e) strict interior"), ("LeftOpenInterval{T}", "(s, e] lookback")),
        (3.75, ("LeftRayInterval{T}", "(-∞, e] (InfiniteTrait)"), ("RightRayInterval{T}", "[s, +∞) (InfiniteTrait)")),
    ]
    for (y, (lt, lb), (rt, rb)) in iv_rows:
        ax.plot([9.00, 11.50], [y, y], color="#2563eb", lw=1.2, zorder=2)
        draw_node(ax, 9.00, y, 2.35, 0.68, lt, lb, bg="#2563eb", border="#1e3a8a", title_fs=7.7, body_fs=6.6)
        draw_node(ax, 11.50, y, 2.35, 0.68, rt, rb, bg="#2563eb", border="#1e3a8a", title_fs=7.7, body_fs=6.6)

    ax.plot([12.68, 12.68], [1.80, 8.02], color="#1d4ed8", lw=1.2, zorder=2)
    ax.plot([10.25, 12.68], [8.02, 8.02], color="#1d4ed8", lw=1.2, zorder=2)

    ax.plot([12.50, 12.68], [2.75, 2.75], color="#1d4ed8", lw=1.2, zorder=2)
    draw_node(ax, 10.25, 2.75, 4.5, 0.68,
              "IntervalSet{T}  &  IntervalBox{N, T}",
              "Canonical sorted disjoint union & N-D hyperrectangle",
              bg="#1d4ed8", border="#1e3a8a", title_fs=8.0, body_fs=6.8)

    ax.plot([12.50, 12.68], [1.80, 1.80], color="#3b82f6", lw=1.2, linestyle="--", zorder=2)
    draw_node(ax, 10.25, 1.80, 4.5, 0.68,
              "QuotientSet{T, Q} & PartitionSet{T}  [Upcoming]",
              "Equivalence Classes & Covers (OrderAndQuotient.jl)",
              bg="#dbeafe", border="#3b82f6", title_col="#1e3a8a", body_col="#1e40af",
              ls="--", title_fs=7.8, body_fs=6.6)

    plt.tight_layout()
    path = os.path.join(OUT_DIR, "civicset_type_hierarchy.png")
    plt.savefig(path, dpi=200)
    plt.close(fig)
    print(f"Saved {path}")

if __name__ == "__main__":
    plot_module_dependencies()
    plot_set_type_hierarchy()
