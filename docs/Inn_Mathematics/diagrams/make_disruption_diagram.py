import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(13.5, 10), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Atomic Disruption Recovery: place_out_of_order! Morphism", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530")
ax.text(50, 93.8, "Coordinated Set Transfers Across RoomPartition, GuestPartition, Operational Fiber σ, and Causal Ledger DAG",
        ha="center", va="center", fontsize=9.8, color="#4a5568")

# Helper: Stage Band
def draw_band(y, h, title, subtitle, bg="#f8fafc", border="#cbd5e0"):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.2",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.5, title, ha="left", va="top",
            fontsize=9.2, fontweight="bold", color="#1a202c", zorder=2)
    ax.text(96.5, y + h - 1.5, subtitle, ha="right", va="top",
            fontsize=8.0, style="italic", color="#4a5568", zorder=2)

# Helper: Box
def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", title_color="#1a202c"):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3,rounding_size=1.0",
                         facecolor=fill, edgecolor=edge, linewidth=1.5, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.6, title, ha="center", va="top",
            fontsize=8.8, fontweight="bold", color=title_color, zorder=4)
    ax.text(x + w/2, y + h*0.36, body, ha="center", va="center",
            fontsize=7.5, family="monospace", color="#1a202c", zorder=4)

# Helper: Arrow
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle="-|>", color=color, lw=1.4, mutation_scale=12),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.2, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6)

# ---------------------------------------------------------
# STAGE 1: Pre-Disruption Certified State Σ (Window [12, 16))
# ---------------------------------------------------------
draw_band(71.5, 19.0, "1. Pre-Disruption State Σ  (Window [12, 16))",
          "Emergency Trigger: Pipe Burst in R102 across W_rep = [12, 16)", bg="#f7fafc", border="#a0aec0")

draw_box(4,  73.2, 29, 13.0, "RoomPartition P_R([12, 16))",
         "A: {R104, R105}\nB: {R101, R102}   O: ∅", fill="#ffffff", edge="#2f855a")
draw_box(35.5, 73.2, 29, 13.0, "GuestPartition & Bijection α",
         "G_res: {G88}  |  α: (G88, [12,16), R102)\nRoomType κ: R102 ⊆ R105 (Compatible)", fill="#ffffff", edge="#2b6cb0")
draw_box(67, 73.2, 29, 13.0, "Operational Fiber & Staff Gate",
         "σ(R102) = :Ready (Not Occupied)\nEmp(:E12) ∈ S_on ∧ :PlaceOutOfOrder", fill="#ffffff", edge="#c05621")

# ---------------------------------------------------------
# STAGE 2: Atomic Composite Morphism Execution
# ---------------------------------------------------------
draw_band(43.5, 24.5, "2. Atomic Higher-Order Morphism: place_out_of_order!(Σ, R102, [12, 16))",
          "All 4 Sub-Steps Execute Atomically or Roll Back Cleanly", bg="#fffaf0", border="#ed8936")

draw_box(4,  45.5, 20.5, 18.0, "Step A: Safety & Fiber",
         "Check σ(R102) ∉ {:CheckedIn,\n:DueOut} (Axiom 5)\nSet σ'(R102) := :Dirty",
         fill="#fff5f5", edge="#c53030", title_color="#9b2c2c")

draw_box(27, 45.5, 21.5, 18.0, "Step B: Replacement Search",
         "C_rep = (⋂ A(I_k)) \\ {R102}\nFilter κ(R102) ⊆ κ(r_new)\nSelect r_new = R105",
         fill="#ebf8ff", edge="#2b6cb0", title_color="#1a365d")

draw_box(51, 45.5, 22.0, 18.0, "Step C: Set Transfers",
         "R102: B ⇒ A ⇒ O on [12,16)\nR105: A ⇒ B on [12,16)\n(A' ⊔ B' ⊔ O' = U_R)",
         fill="#f0fff4", edge="#2f855a", title_color="#22543d")

draw_box(75.5, 45.5, 20.5, 18.0, "Step D: Rebind α & Tx",
         "α' replaces R102 ↦ R105\nTx #904 preserves status\nG88 stays in G_res",
         fill="#faf5ff", edge="#6b46c1", title_color="#44337a")

draw_arrow(24.7, 54.5, 26.8, 54.5)
draw_arrow(48.7, 54.5, 50.8, 54.5)
draw_arrow(73.2, 54.5, 75.3, 54.5)

# Vertical connector Stage 1 -> Stage 2
draw_arrow(50, 71.2, 50, 68.3, "FOL Guards Verified", lx=8.5, ly=0.2, color="#c05621")

# ---------------------------------------------------------
# STAGE 3: Post-Disruption State Σ' & Causal Ledger DAG
# ---------------------------------------------------------
draw_band(3.0, 37.0, "3. Post-Disruption Certified State Σ' & Self-Citing Provenance DAG",
          "Zero Orphaned Guests  |  R102 Locked Until Housekeeping Clears :Dirty → :Ready", bg="#ebf8ff", border="#3182ce")

# Left side: Updated State Σ'
draw_box(4, 21.5, 43, 14.0, "Updated RoomPartition P_R'([12, 16)) & Fiber σ'",
         "A': {R104}   B': {R101, R105}   O': {R102}\nσ'(R102) = :Dirty  (Blocks check-in after day 16 until cleaned)",
         fill="#ffffff", edge="#2f855a")

draw_box(4, 5.0, 43, 14.0, "Updated GuestPartition & Assignment α'",
         "G_res': {G88} (Conserved: |B'| = |G_res'| + |G_in'|)\nα': (G88, [12, 16), R105)  |  0 Async Sagas Needed",
         fill="#ffffff", edge="#2b6cb0")

# Right side: 4-Node Causal Ledger DAG
ax.text(74.5, 35.8, "Emitted Causal Ledger DAG (ActiveLedger / Neo4j)", ha="center", va="top",
        fontsize=8.8, fontweight="bold", color="#1a365d", zorder=4)

draw_box(51.5, 23.0, 21, 10.5, "Token #40: MaintenanceHold",
         "R102: A⇒O, σ':=:Dirty\nCite: Eilenberg (1974)", fill="#ffffff", edge="#c53030")
draw_box(75.5, 23.0, 21, 10.5, "Token #41: CancelRelease",
         "R102: B⇒A on [12,16)\nParent: [#40]", fill="#ffffff", edge="#2f855a")
draw_box(51.5, 5.5, 21, 10.5, "Token #42: RebookReplace",
         "R105: A⇒B on [12,16)\nParent: [#41]", fill="#ffffff", edge="#2b6cb0")
draw_box(75.5, 5.5, 21, 10.5, "Token #43: GuestRelocated",
         "G88: R102 ↦ R105\nParents: [#41, #42]", fill="#ffffff", edge="#6b46c1")

# DAG Edges
draw_arrow(72.7, 28.2, 75.3, 28.2, color="#2d3748")
draw_arrow(82.0, 22.8, 65.0, 16.2, label="derived_from", lx=-3.5, ly=0.3, color="#2d3748")
draw_arrow(86.0, 22.8, 86.0, 16.2, color="#2d3748")
draw_arrow(72.7, 10.7, 75.3, 10.7, color="#2d3748")

# Vertical connector Stage 2 -> Stage 3
draw_arrow(50, 43.2, 50, 40.3, "Commit Valid(Σ', #43)", lx=9.0, ly=0.2, color="#2b6cb0")

out_path = pathlib.Path(__file__).resolve().parent / "disruption_recovery.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
