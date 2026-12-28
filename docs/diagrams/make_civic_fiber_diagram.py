import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.5, 10.2), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Civic Fiber Architecture: AbstractCivicFiber{B, V} (π : E → B)", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Domain-Agnostic External Attribute Projections Equipping Immutable Base Elements (B)",
        ha="center", va="center", fontsize=9.6, color="#4a5568", parse_math=False)

def draw_band(y, h, title, bg, border):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.3, title, ha="left", va="top",
            fontsize=8.4, fontweight="bold", color=border, zorder=2, parse_math=False)

def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#c05621", lw=1.5, title_size=8.4, body_size=6.6):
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
draw_band(71.5, 19.5, "1. MATHEMATICAL FIBER ROOT (ZERO FIELDS — PURE PROJECTION CONTRACT)", "#fffaf0", "#c05621")

draw_box(4.0, 73.0, 58.0, 13.5, "abstract type AbstractCivicFiber{B, V} end",
         "• Universal Contract: fiber_at(F, b::B) -> V, callable F(b) -> V, & has_fiber_key(F, b) -> Bool\n"
         "• Preserves Value Purity: Base symbols b ∈ B remain lightweight IDs with zero payload bloat\n"
         "• Decoupled Multi-Fiber Attachment: Attach arbitrarily many fibers F₁, F₂, ... to base B",
         fill="#ffffff", edge="#c05621", lw=2.0, title_size=8.8, body_size=7.0)

draw_box(65.5, 73.0, 30.5, 13.5, "Ownership, Promotion & Mutation Rules",
         "• Defensive Copies: External U & Dict copied\n"
         "• Auto-Promotion: set_fiber on ConstantFiber\n"
         "  promotes to DictFiber or IndexedFiber\n"
         "• State-Bearing Only: No set_fiber on views",
         fill="#ebf8ff", edge="#2b6cb0", lw=1.4, title_size=8.6, body_size=6.8)

# MIDDLE LAYER: 6 Concrete Fiber Representations
draw_band(33.5, 32.5, "2. CONCRETE FIBER REPRESENTATIONS (6 SUBTYPES OF AbstractCivicFiber{B, V})", "#f0fff4", "#2f855a")

boxes = [
    (3.6,  "ConstantFiber{B, V}",   "#ffffff", "#2f855a",
     "val::V\n\n• O(1) scalar storage\n• ∀b ∈ B -> val\n• Auto-promotes on\n  set_fiber"),
    (19.3, "IndexedFiber{B, V}",    "#ffffff", "#2f855a",
     "U::Vector, vals::Vector\n\n• Dense carrier array\n• ~250 to 10M+ items\n• < 1 μs lookup (pairs\n  with BitCivicSet)"),
    (35.0, "DictFiber{B, V}",       "#fffaf0", "#dd6b20",
     "map::Dict + fallback\n\n• Sparse hash map\n• 0 to ~250 overrides\n• Open dynamic keys\n  with default"),
    (50.7, "DerivedFiber{B, V, Fn}","#fffaf0", "#dd6b20",
     "fn::Fn (g ∘ F, ⟨F₁,F₂⟩)\n\n• 0 bytes storage\n• Computed on demand\n• Zero redundant\n  state drift"),
    (66.4, "PiecewiseFiber{B, V}",  "#faf5ff", "#6b46c1",
     "fibers::Tuple (2..~24)\n\n• Zero-copy coproduct\n• First has_fiber_key\n• Pairs with\n  CompositeCivicSet"),
    (82.1, "RestrictedFiber{B, V}", "#faf5ff", "#6b46c1",
     "fiber::F, domain::S\n\n• Domain-scoped π|_S\n• Exact has_fiber_key\n• Safe layered\n  overrides")
]

for x, title, fill, edge, body in boxes:
    draw_box(x, 35.8, 14.3, 25.8, title, body, fill=fill, edge=edge, title_size=7.7, body_size=6.3)

# Subtype arrows
targets = [12.0, 22.0, 32.0, 42.0, 52.0, 60.0]
for (x, _, _, edge, _), tx in zip(boxes, targets):
    draw_arrow(x + 7.15, 62.0, tx, 72.6, "<:", lx=-1.3, ly=0.0, color=edge)

# BOTTOM LAYER
draw_band(3.0, 26.8, "3. SUBGRADE BRIDGES (HOW FIBERS CONNECT SETS, FOL & PROVENANCE)", "#faf5ff", "#6b46c1")

draw_box(4.0, 4.8, 28.5, 20.2, "Fiber → PredicateSet{B}",
         "• where_fiber(F, pred) checks has_fiber_key(F, b)\n"
         "  before pred(F(b)) — safe false on unknown keys\n"
         "• Intersects cleanly with BitCivicSet{B}\n"
         "• Zero intermediate allocations",
         fill="#ffffff", edge="#2f855a", title_size=8.6, body_size=6.8)

draw_box(35.5, 4.8, 29.0, 20.2, "Fiber → FOL FuncTerm Bridge",
         "• Callable functor: F(b) = fiber_at(F, b)\n"
         "• Binds directly into FOL env as FuncTerm\n"
         "• Works across PiecewiseFiber & CompositeCivicSet\n"
         "  with full mathematical signage",
         fill="#ffffff", edge="#6b46c1", title_size=8.6, body_size=6.8)

draw_box(67.5, 4.8, 28.5, 20.2, "Operation Provenance (AbstractLedger)",
         "• set_fiber & promote_indexed record copy-on-write\n"
         "  transitions in ActiveLedger\n"
         "• PiecewiseFiber routes updates to child fibers\n"
         "• Zero cost under NullLedger()",
         fill="#ffffff", edge="#2b6cb0", title_size=8.6, body_size=6.8)

draw_arrow(18.0, 25.4, 18.0, 33.1, "Filters Sets", lx=-4.5, ly=0.0, color="#2f855a", style="<|-|>")
draw_arrow(50.0, 25.4, 50.0, 33.1, "Evaluates in FOL", lx=-5.4, ly=0.0, color="#6b46c1", style="<|-|>")
draw_arrow(81.5, 25.4, 81.5, 33.1, "Audits Updates", lx=5.0, ly=0.0, color="#2b6cb0", style="<|-|>")

out_path = pathlib.Path(__file__).resolve().parent / "civic_fiber_structure.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
