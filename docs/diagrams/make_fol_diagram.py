import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.0, 10.2), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Dual-Purpose First-Order Logic AST: AbstractFormula{S}", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "One Immutable AST Driving Symbolic Signage, Pre-Flight Introspection & Trait-Guarded Execution",
        ha="center", va="center", fontsize=9.6, color="#4a5568", parse_math=False)

# Helper: Band
def draw_band(y, h, title, bg, border):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.3, title, ha="left", va="top",
            fontsize=8.4, fontweight="bold", color=border, zorder=2, parse_math=False)

# Helper: Box
def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#6b46c1", lw=1.5, title_size=8.8, body_size=7.0):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35,rounding_size=1.1",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.3, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.38, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

# Helper: Arrow
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="-|>", ls="-"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.45, linestyle=ls, mutation_scale=12),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.0, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# ---------------------------------------------------------
# TOP LAYER: Symbolic AST Nodes & Canonical Law Library
# ---------------------------------------------------------
draw_band(68.5, 22.5, "1. IMMUTABLE FOL AST & CANONICAL LAW LIBRARY (TWO-VALUED LOGIC)", "#faf5ff", "#6b46c1")

draw_box(4.0, 70.2, 54.0, 16.2, "Terms, Atomic Predicates, Connectives & Quantifiers",
         "• Terms: VarTerm{S}, ConstTerm{S}, FuncTerm{S, Tuple} (stack-allocated args)\n"
         "• Atoms & Connectives: PredicateAtom, EqualityAtom + all 16 truth-functional\n"
         "  connectives (¬, ∧, ∨, →, iff, xor, nand, nor, xnor, nonimplication, converse)\n"
         "• Bounded Quantifiers: ForAllFormula (∀), ExistsFormula (∃), ExistsUniqueFormula (∃!)",
         fill="#ffffff", edge="#6b46c1", lw=2.0)

draw_box(61.5, 70.2, 34.5, 16.2, "Canonical Law Builders",
         "• Set Relations: subset (⊆), disjoint (∩ = ∅),\n"
         "  set_equality (A = B)\n"
         "• Mapping Laws: domain_restriction,\n"
         "  closure, injective, surjective, bijective\n"
         "• Reusable across all Domain Algebras",
         fill="#ebf8ff", edge="#2b6cb0", lw=1.4)

# ---------------------------------------------------------
# MIDDLE LAYER: Three Simultaneous AST Projections
# ---------------------------------------------------------
draw_band(34.5, 30.0, "2. THREE SIMULTANEOUS PROJECTIONS FROM ONE AST", "#f0fff4", "#2f855a")

draw_box(4.0, 36.5, 28.5, 23.5, "Projection A: Symbolic Signage",
         "render(φ) -> String\n\n"
         "• Renders canonical math notation:\n"
         "  ∀r ∈ Booked.(σ(r) = Ready)\n"
         "• Eliminates drift between formal\n"
         "  specification & runtime logic\n"
         "• Attaches directly to audit tokens",
         fill="#ffffff", edge="#2f855a")

draw_box(35.75, 36.5, 28.5, 23.5, "Projection B: Introspection",
         "free_vars(φ) -> Set{Symbol}\n\n"
         "• Strips locally bound quantifier vars\n"
         "  (∀x, ∃x, ∃!x) including shadowed vars\n"
         "• Reports exact unbound symbols needed\n"
         "  by env (validate_env pre-flight)\n"
         "• Drives dynamic UI & agent queries",
         fill="#fffaf0", edge="#dd6b20")

draw_box(67.5, 36.5, 28.5, 23.5, "Projection C: Fast Execution",
         "evaluate(φ, env) -> Bool\n\n"
         "• Stack-allocated ScopedEnv bindings\n"
         "• Short-circuiting ∧, ∨, →, ∀, ∃, ∃!\n"
         "• Trait-Guarded: Queries IsFinite(dom)\n"
         "  before scanning (blocks infinite\n"
         "  set quantification safely)",
         fill="#ffffff", edge="#6b46c1")

# Projection arrows from AST down to all 3 middle boxes
draw_arrow(22.0, 69.8, 18.0, 60.4, "render", lx=-3.2, ly=0.0, color="#2f855a")
draw_arrow(38.0, 69.8, 50.0, 60.4, "free_vars", lx=3.5, ly=0.0, color="#dd6b20")
draw_arrow(50.0, 69.8, 81.5, 60.4, "evaluate", lx=4.5, ly=0.0, color="#6b46c1")

# ---------------------------------------------------------
# BOTTOM LAYER: Subgrade Integration & Upstream Capabilities
# ---------------------------------------------------------
draw_band(3.0, 27.5, "3. SUBGRADE WIRING & UPSTREAM CAPABILITIES", "#ebf8ff", "#2b6cb0")

draw_box(4.0, 4.8, 28.5, 21.0, "CivicSet & CivicFiber Wiring",
         "• member_of(x, S) queries x ∈ S across\n"
         "  Finite, BitSet & Predicate sets\n"
         "• Callable CivicFibers F(b) bind straight\n"
         "  into FuncTerm(:σ, r) with zero glue",
         fill="#ffffff", edge="#2f855a")

draw_box(35.75, 4.8, 28.5, 21.0, "Proof-Carrying Ledger Tokens",
         "• evaluate(ledger, φ, env) emits 1\n"
         "  ProvenanceToken under ActiveLedger\n"
         "• Carries render(φ) signage in NDJSON\n"
         "• Zero cost under NullLedger()",
         fill="#ffffff", edge="#2b6cb0")

draw_box(67.5, 4.8, 28.5, 21.0, "Upstream System Capabilities",
         "• Neuro-Symbolic AI Guardrails: agents\n"
         "  inspect failing rules & recover safely\n"
         "• Self-Configuring UIs via free_vars\n"
         "• Counterfactual epoch replay",
         fill="#ffffff", edge="#c05621")

draw_arrow(18.0, 36.1, 18.0, 26.2, "Evaluates Over", lx=-4.8, ly=0.0, color="#2f855a", style="<|-|>")
draw_arrow(50.0, 36.1, 50.0, 26.2, "Cites Signage", lx=-4.8, ly=0.0, color="#2b6cb0", style="<|-|>")
draw_arrow(81.5, 36.1, 81.5, 26.2, "Enables", lx=3.8, ly=0.0, color="#c05621", style="<|-|>")

out_path = pathlib.Path(__file__).resolve().parent / "fol_signage_architecture.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
