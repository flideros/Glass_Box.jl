import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(14.5, 10.0), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Symbolic Domain Kernel & Executable Domain Algebras", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Deterministic Julia Kernel (Phases 1–3) Governing Domain Algebras (Phase 4), AI Agents & Commercial I/O",
        ha="center", va="center", fontsize=9.8, color="#4a5568", parse_math=False)

# Helper: Box
def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", lw=1.6, title_size=9.2, body_size=7.6):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35,rounding_size=1.2",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.5, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.38, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

# Helper: Gate Pill
def draw_gate(x, y, w, h, title, rule, fill="#fffaf0", edge="#dd6b20"):
    gate = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.25,rounding_size=1.4",
                          facecolor=fill, edgecolor=edge, linewidth=1.8, linestyle="--", zorder=5)
    ax.add_patch(gate)
    ax.text(x + w/2, y + h*0.66, title, ha="center", va="center",
            fontsize=7.8, fontweight="bold", color="#9c4221", zorder=6, parse_math=False)
    ax.text(x + w/2, y + h*0.28, rule, ha="center", va="center",
            fontsize=7.0, family="DejaVu Sans", color="#1a202c", zorder=6, parse_math=False)

# Helper: Arrow
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="-|>"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.5, mutation_scale=13),
                zorder=4)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.2, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.2", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=7, parse_math=False)

# ---------------------------------------------------------
# CENTER: Glass_Box Execution Core (Phases 1–4)
# ---------------------------------------------------------
kernel_bg = FancyBboxPatch((27.5, 27.0), 45.0, 44.0, boxstyle="round,pad=0.6,rounding_size=2.0",
                           facecolor="#ebf8ff", edgecolor="#2b6cb0", linewidth=2.4, zorder=1)
ax.add_patch(kernel_bg)
ax.text(50, 69.5, "GLASS_BOX JULIA EXECUTION CORE", ha="center", va="top",
        fontsize=10.2, fontweight="bold", color="#1a365d", zorder=2, parse_math=False)
ax.text(50, 66.8, "Cache-Resident (~2 MB – 290 MB)  |  < 5 μs Set Algebra  |  Zero-Trust Referee",
        ha="center", va="top", fontsize=7.8, style="italic", color="#2c5282", zorder=2, parse_math=False)

draw_box(29.8, 49.0, 40.4, 15.0, "Phase 4: Proprietary Domain Algebras (Competitive IP Moat)",
         "• Closed Business Algebras: InnAlgebra | PricingAlgebra | PackingAlgebra\n"
         "• Custom Axioms, HOL Gluing Laws, SLAs & Recovery Morphisms\n"
         "• Introspectable Specification = Live Executable Data Structure",
         fill="#ffffff", edge="#6b46c1", title_size=8.9, body_size=7.2)

draw_box(29.8, 30.0, 40.4, 16.0, "Phases 1–3: Symbolic Domain Kernel (Domain-Agnostic)",
         "• Phase 1 (Subgrade): isbits Symbols, Boolean Sets, Intervals [s, e), FOL\n"
         "• Phase 2 (Structural Fill): Axiom Categories, Fibers, Sheaves, Monoids (⊕, ⊗)\n"
         "• Phase 3 (Reinforcement): Railroad Valid/Violation, cata Folds, Pullbacks",
         fill="#f7fafc", edge="#2b6cb0", title_size=8.9, body_size=7.2)

# ---------------------------------------------------------
# LEFT: Probabilistic AI Agents & Self-Configuring UIs
# ---------------------------------------------------------
draw_box(2.0, 41.0, 20.0, 26.0, "Autonomous AI Agents &\nSelf-Configuring UIs",
         "• LLM Concierges & Ops Bots\n• Dynamic UI Forms\n• High Creativity / Exploration\n\n"
         "Risk Without Kernel:\nHallucinated bookings,\nbypassed rules, state drift",
         fill="#fff5f5", edge="#c53030", title_size=8.6, body_size=7.1)

draw_gate(14.5, 27.0, 18.0, 9.0, "AI Guardrail Boundary",
          "Propose Intent →\nValid(Σ', tok) | Violation", fill="#fffaf0", edge="#dd6b20")

draw_arrow(12.0, 40.6, 19.0, 36.4, color="#c53030")
draw_arrow(25.0, 36.4, 29.4, 43.0, label="Zero-Trust Gate", lx=-5.2, ly=0.3, color="#dd6b20", style="<|-|>")

# ---------------------------------------------------------
# RIGHT: Existing Commercial Enterprise Systems (Peripheral I/O)
# ---------------------------------------------------------
draw_box(78.0, 41.0, 20.0, 26.0, "Commercial Enterprise\nEcosystem (Peripheral I/O)",
         "• Payment Vaults (Stripe)\n• Global OTA Channels\n• HR / Payroll (Workday)\n• Mobile Housekeeping Apps\n\n"
         "Role:\nCommodity plumbing &\nexternal event producers",
         fill="#f7fafc", edge="#4a5568", title_size=8.6, body_size=7.1)

draw_gate(67.5, 27.0, 18.0, 9.0, "Anti-Corruption Gates",
          "Opaque IDs, :Ready,\nSettled Cash Actuals", fill="#f0fff4", edge="#2f855a")

draw_arrow(88.0, 40.6, 81.0, 36.4, color="#4a5568")
draw_arrow(75.0, 36.4, 70.6, 43.0, label="Clean Interfaces", lx=5.2, ly=0.3, color="#2f855a", style="<|-|>")

# ---------------------------------------------------------
# TOP: Strategic Value (Niche Today -> Necessity Tomorrow)
# ---------------------------------------------------------
draw_box(24.0, 77.5, 52.0, 12.0, "Strategic Positioning: High-Stakes Niche Today → AI Necessity Tomorrow",
         "• Immediate Niche: High-utilization domains (Hospitality, Aviation, Cold-Chain, Manufacturing)\n"
         "• Emerging Mass Need: Un-bypassable mathematical referee for AI-automated enterprises",
         fill="#faf5ff", edge="#6b46c1", title_size=9.0, body_size=7.4)

draw_arrow(50.0, 71.4, 50.0, 77.1, color="#6b46c1", style="<|-|>")

# ---------------------------------------------------------
# BOTTOM: Forensic Provenance & Epoch Archive Sink
# ---------------------------------------------------------
draw_box(22.0, 3.0, 56.0, 14.5, "Forensic Provenance Semiring & Bounded Epoch Archive (NDJSON / Neo4j)",
         "• Append-Only NDJSON Stream: Every Valid & Violation token cites its governing axiom & parent DAG\n"
         "• Forensic Accounting: 100% physical-to-financial parity across stratified TransactionSet (T)\n"
         "• Bounded Memory: Completed fiscal epochs Σ(H_k) seal at seams and archive cleanly",
         fill="#f7fafc", edge="#2b6cb0", title_size=9.0, body_size=7.3)

draw_arrow(50.0, 26.6, 50.0, 17.9, label="Proof-Carrying Ledger Stream", lx=10.5, ly=0.0, color="#2b6cb0", style="-|>")

out_path = pathlib.Path(__file__).resolve().parent / "kernel_architecture.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
