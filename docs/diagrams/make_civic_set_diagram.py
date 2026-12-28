import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.5, 10.0), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Julia Set Architecture: AbstractCivicSet{T} vs. Base.AbstractSet{T}", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Extensional Set-Theoretic Membership (x ∈ S) Across Finite, BitSet, Predicate, Infinite & Composite Sets",
        ha="center", va="center", fontsize=9.6, color="#4a5568", parse_math=False)

def draw_band(y, h, title, bg, border):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.3, title, ha="left", va="top",
            fontsize=8.4, fontweight="bold", color=border, zorder=2, parse_math=False)

def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", lw=1.5, title_size=8.5, body_size=6.7):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.32,rounding_size=1.0",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.2, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.38, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="-|>", ls="-"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.4, linestyle=ls, mutation_scale=11),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=6.8, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.16", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# TOP LAYER
draw_band(71.5, 19.5, "1. MATHEMATICAL ROOT TYPES (ZERO FIELDS — PURE TAXONOMY)", "#ebf8ff", "#2b6cb0")

draw_box(4.0, 73.0, 56.0, 13.5, "abstract type AbstractCivicSet{T} end",
         "• Decoupled from Base.AbstractSet{T} (prevents infinite loops on Predicate / Infinite sets)\n"
         "• Unified Extensional == & hash across all finite representations (independent of carrier order)\n"
         "• Parameter {T}: Enforces domain safety by default while allowing CompositeCivicSet narrowing",
         fill="#ffffff", edge="#2b6cb0", lw=2.0, title_size=8.8, body_size=6.9)

draw_box(63.5, 73.0, 32.5, 13.5, "Julia Stdlib: Base.AbstractSet{T}",
         "• Finite enumerable collection interface\n"
         "• Requires length(S) & iterate(S)\n"
         "• Bridged via iterate methods on finite\n"
         "  CivicSet subtypes (O(N) deduplicated)",
         fill="#fff5f5", edge="#c53030", lw=1.4, title_size=8.6, body_size=6.8)

# MIDDLE LAYER: 5 Concrete Set Representations
draw_band(34.5, 31.5, "2. CONCRETE SET REPRESENTATIONS (5 SUBTYPES OF AbstractCivicSet{T})", "#f0fff4", "#2f855a")

set_boxes = [
    (3.6,  "FiniteCivicSet{T}",          "#ffffff", "#2f855a",
     "items::Set{T} (copied)\n\n• 0 to ~250 items\n• Local attribute bundles\n• FiniteCivicSet{Any} for\n  mixed-type ZFC sets"),
    (22.5, "BitCivicSet{T}",             "#ffffff", "#2f855a",
     "U::Vector, mask::BitSet\n\n• ~250 to 10M+ items\n• Validated carrier index_map\n• < 5 μs bitwise ∪, ∩, \\, △\n  & complement"),
    (41.4, "PredicateSet{T, F}",         "#fffaf0", "#dd6b20",
     "pred::F ({x | P(x)})\n\n• 0 to ∞ (0 bytes)\n• Lazy intensional filter\n• Symbolic complement ¬P\n• Materializes on ∩ Finite"),
    (60.3, "InfiniteGeneratorSet{T, G}", "#fffaf0", "#dd6b20",
     "membership_pred::G\n\n• Countable ℵ₀ (0 bytes)\n• Discrete timelines / ℕ\n• length & scans blocked\n  via InfiniteTrait"),
    (79.2, "CompositeCivicSet{C}",       "#faf5ff", "#6b46c1",
     "children::Tuple (2..~24)\n\n• Zero-copy child pointers\n• Auto-flattens to depth 1\n• Joins distinct universes\n  (U_R ∪ U_S ∪ U_L)")
]

for x, title, fill, edge, body in set_boxes:
    draw_box(x, 36.8, 17.2, 24.8, title, body, fill=fill, edge=edge, title_size=8.0, body_size=6.4)

targets = [11.0, 23.0, 35.0, 46.0, 56.0]
for (x, _, _, edge, _), tx in zip(set_boxes, targets):
    draw_arrow(x + 8.6, 62.0, tx, 72.6, "<:", lx=-1.5, ly=0.0, color=edge)

draw_arrow(86.0, 62.0, 76.0, 72.6, "Base.iterate", lx=5.2, ly=-0.4, color="#c53030", ls="--")

# BOTTOM LAYER
draw_band(3.0, 27.8, "3. ORTHOGONAL LAYERS & SAFETY GUARDS (ZERO BLOAT)", "#faf5ff", "#6b46c1")

draw_box(4.0, 4.8, 28.5, 21.2, "Holy Traits & Powerset Guards",
         "• IsFinite: FiniteTrait vs. InfiniteTrait\n"
         "• IsCountable: CountableTrait vs. Uncountable\n"
         "• Powerset capped by policy (max_elements)\n"
         "  & MAX_POWERSET_BITS (62) overflow ceiling",
         fill="#ffffff", edge="#6b46c1", title_size=8.6, body_size=6.8)

draw_box(35.5, 4.8, 29.0, 21.2, "CivicFiber{B, V} (π : E → B)",
         "• External mapping: fiber_at(F, b::B) -> V\n"
         "• PiecewiseFiber pairs with CompositeCivicSet\n"
         "• Keeps base elements immutable\n"
         "• Zero overhead during set intersections",
         fill="#ffffff", edge="#c05621", title_size=8.6, body_size=6.8)

draw_box(67.5, 4.8, 28.5, 21.2, "Operation Provenance (AbstractLedger)",
         "• Emits 1 ProvenanceToken per set op\n"
         "  with frozen signage & operand labels\n"
         "• Never emits per iterated element\n"
         "• ActiveLedger vs. NullLedger (0 bytes)",
         fill="#ffffff", edge="#2b6cb0", title_size=8.6, body_size=6.8)

draw_arrow(18.0, 26.4, 18.0, 34.1, "Dispatches ∀S", lx=-4.8, ly=0.0, color="#6b46c1", style="<|-|>")
draw_arrow(50.0, 26.4, 50.0, 34.1, "Equips Base B", lx=-4.8, ly=0.0, color="#c05621", style="<|-|>")
draw_arrow(81.5, 26.4, 81.5, 34.1, "Records Ops ∀S", lx=5.2, ly=0.0, color="#2b6cb0", style="<|-|>")

out_path = pathlib.Path(__file__).resolve().parent / "civic_set_structure.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
