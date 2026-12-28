import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.5, 11.5), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 97.2, "Inn Universe Context Map & Logical Boundary Gates", ha="center", va="center",
        fontsize=16, fontweight="bold", color="#1a2530")
ax.text(50, 94.4, "Modeling Up to Five Mathematical Interfaces: Zero External Complexity Bleeds Into Core Set Algebra",
        ha="center", va="center", fontsize=9.8, color="#4a5568")

# Helper: Rounded Box
def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", lw=1.6, title_size=9.0, body_size=7.5):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35,rounding_size=1.2",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.4, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4)
    ax.text(x + w/2, y + h*0.36, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4)

# Helper: Boundary Gate Pill
def draw_gate(x, y, w, h, title, rule, fill="#fffaf0", edge="#dd6b20"):
    gate = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.25,rounding_size=1.4",
                          facecolor=fill, edgecolor=edge, linewidth=1.8, linestyle="--", zorder=5)
    ax.add_patch(gate)
    ax.text(x + w/2, y + h*0.67, title, ha="center", va="center",
            fontsize=7.6, fontweight="bold", color="#9c4221", zorder=6)
    ax.text(x + w/2, y + h*0.27, rule, ha="center", va="center",
            fontsize=7.0, family="DejaVu Sans", color="#1a202c", zorder=6)

# Helper: Clean Bidirectional / Directed Arrow
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="<|-|>"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.45, mutation_scale=12),
                zorder=4)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.0, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=7)

# ---------------------------------------------------------
# CENTER: Certified Inn Mathematical Universe (Core Kernel)
# Sits strictly inside x =, y = [26, 70]
# ---------------------------------------------------------
core_bg = FancyBboxPatch((30, 26), 40, 44, boxstyle="round,pad=0.5,rounding_size=1.8",
                         facecolor="#ebf8ff", edgecolor="#2b6cb0", linewidth=2.2, zorder=1)
ax.add_patch(core_bg)
ax.text(50, 68.6, "CERTIFIED INN MATHEMATICAL UNIVERSE (Σ)", ha="center", va="top",
        fontsize=9.8, fontweight="bold", color="#1a365d", zorder=2)
ax.text(50, 66.0, "Pure Set Algebra & First-Order Logic  (~2 MB In-Memory State)", ha="center", va="top",
        fontsize=7.7, style="italic", color="#2c5282", zorder=2)

draw_box(31.8, 49.5, 17.2, 13.5, "RoomPartition (P_R)",
         "A ⊔ B ⊔ O = U_R\nRoomType κ & σ(r)\nHalf-Open [s, e)", fill="#ffffff", edge="#2f855a")
draw_box(51.0, 49.5, 17.2, 13.5, "GuestPartition (P_G)",
         "Free ⊔ Res ⊔ In ⊔ Disp\nBijection α(g, W, r)\n|B(t)| = |Res| + |In|", fill="#ffffff", edge="#2b6cb0")
draw_box(31.8, 33.5, 17.2, 13.5, "StaffPartition (P_S)",
         "OnDuty ⊔ Off ⊔ Vac\nRole ρ (:Training)\nRate Functional w(ρ)", fill="#ffffff", edge="#6b46c1")
draw_box(51.0, 33.5, 17.2, 13.5, "Stratified Tx Set (T)",
         "Book ⊔ Ancil ⊔ Maint\n⊔ Purch ⊔ Payroll\nActual Cash & Holds", fill="#ffffff", edge="#2b6cb0")

ax.text(50, 29.0, "Subgrade ActiveLedger DAG  |  Valid(Σ', tok) vs. Violation(rule, tok)", ha="center", va="center",
        fontsize=7.4, fontweight="bold", color="#1a365d",
        bbox=dict(boxstyle="round,pad=0.32", facecolor="#ffffff", edgecolor="#63b3ed", lw=1.1), zorder=4)

# ---------------------------------------------------------
# TOP-LEFT: Federated Pricing Universe (Σ_price)
# ---------------------------------------------------------
draw_box(4.0, 82.5, 42.0, 9.0, "Federated Pricing Universe (Σ_price)",
         "Product Partition: P(U_R) × P(U_amen) × I_H  (U_fixed ⊔ U_purch)\n"
         "(Out of Core: Seasonal Curves, Competitor Rates, Rack Multipliers)",
         fill="#fffaf0", edge="#dd6b20")

draw_gate(8.0, 73.5, 34.0, 5.8, "GATE 1A: Pricing Witness & Sheaf Overlay",
          "QuotedRate Witness ──▶ T_book/T_ancil  |  Overlay Σ_price ×_H Σ", fill="#fffaf0", edge="#dd6b20")

draw_arrow(25.0, 82.1, 25.0, 79.7, color="#dd6b20")
draw_arrow(34.0, 73.2, 39.0, 70.6, label="Rate Slices", lx=-5.2, ly=0.2, color="#dd6b20")

# ---------------------------------------------------------
# TOP-RIGHT: Commercial Payment & OTA Channel Systems
# ---------------------------------------------------------
draw_box(54.0, 82.5, 42.0, 9.0, "External Payment Gateways & OTA Channels",
         "Credit Cards, Corporate Invoicing, Loyalty Points, Tax Engines\n"
         "(Out of Scope: Card Tokenization, Settlement Batches, Retries)",
         fill="#f7fafc", edge="#4a5568")

draw_gate(58.0, 73.5, 34.0, 5.8, "GATE 1B: Commercial Settlement Boundary",
          "r ∈ B(t) ⟹ ∃tx ∈ T_book(t)  |  confirm / abort_tx!", fill="#f7fafc", edge="#2b6cb0")

draw_arrow(75.0, 82.1, 75.0, 79.7, color="#2b6cb0")
draw_arrow(66.0, 73.2, 61.0, 70.6, label="Settlement", lx=5.2, ly=0.2, color="#2b6cb0")

# ---------------------------------------------------------
# LEFT GUTTER: Housekeeping & Gate 2 (Zero Overlap with Core!)
# ---------------------------------------------------------
draw_box(1.5, 49.0, 18.0, 21.0, "Housekeeping & Facilities\nSub-Model (Operations)",
         "Internal Workflows:\n• :Dirty → :Sanitizing\n• :Restocking → :Inspected\n• Construction / Repairs\n(Out of Scope: Checklists\n& Supply SKUs)",
         fill="#f7fafc", edge="#4a5568", title_size=8.4, body_size=6.9)

draw_gate(10.5, 34.5, 17.5, 8.2, "GATE 2: Readiness Gate",
          "check_in ⟹ σ(r) == :Ready\nOOO ⟹ σ'(r) := :Dirty", fill="#f0fff4", edge="#2f855a")

draw_arrow(12.5, 48.6, 16.5, 43.1, color="#2f855a")
draw_arrow(24.0, 43.1, 29.4, 52.0, label="mark_ready!", lx=-4.8, ly=0.4, color="#2f855a")

# ---------------------------------------------------------
# RIGHT GUTTER: External HR & Gate 3 (Zero Overlap with Core!)
# ---------------------------------------------------------
draw_box(80.5, 49.0, 18.0, 21.0, "External HR & Payroll\nEnterprise System",
         "Private Employee Data:\n• SSNs, Addresses, Taxes\n• Individual Wage Rates\n• Overtime & Benefits\n(Out of Scope: Strictly\nBlocked From Inn Core)",
         fill="#fff5f5", edge="#c53030", title_size=8.4, body_size=6.9)

draw_gate(72.0, 34.5, 17.5, 8.2, "GATE 3: Privacy & Auth Gate",
          "Opaque EmpID ∈ U_S (Zero PII)\nTrainee ⟹ Mentor ∈ S_on(t)", fill="#faf5ff", edge="#6b46c1")

draw_arrow(87.5, 48.6, 83.5, 43.1, color="#6b46c1")
draw_arrow(76.0, 43.1, 70.6, 52.0, label="Witness & Cost_ops", lx=5.8, ly=0.4, color="#6b46c1")

# ---------------------------------------------------------
# BOTTOM: Superstructure (Phase 5 UI, AI Agents & Neo4j)
# ---------------------------------------------------------
draw_gate(33.0, 16.2, 34.0, 6.0, "GATE 4: Railroad API & Provenance Sink",
          "JSON Intent ──▶ Valid(Σ', tok) | Violation(rule, tok)", fill="#ebf8ff", edge="#3182ce")

draw_box(22.0, 2.5, 56.0, 10.5, "Superstructure (Phase 5): Self-Configuring UI, AI Concierge & Neo4j Graph",
         "• Reads intrinsic bounds (Min/Max/Amenities) directly from Σ — zero duplicated validation\n"
         "• AI Agents act safely inside FOL proof guardrails  |  ActiveLedger streams causal DAG to Neo4j",
         fill="#f7fafc", edge="#2b6cb0")

draw_arrow(50.0, 25.4, 50.0, 22.6, color="#3182ce")
draw_arrow(50.0, 15.8, 50.0, 13.4, label="Bounds & Ledger Stream", lx=9.2, ly=0.1, color="#3182ce")

out_path = pathlib.Path(__file__).resolve().parent / "inn_boundaries.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
