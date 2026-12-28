import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(14.5, 9.6), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Inn Domain Mathematical Universe", ha="center", va="center",
        fontsize=16, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Base Spaces & Local Fibers, Time-Indexed Partitions (I_k ↦ Part), & Spatio-Temporal Composition",
        ha="center", va="center", fontsize=9.6, color="#4a5568", parse_math=False)

# Tier Band Helper
def draw_band(y, h, title, bg_color, border_color):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg_color, edgecolor=border_color, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.5, title, ha="left", va="top",
            fontsize=8.4, fontweight="bold", color=border_color, zorder=2, parse_math=False)

# Node Box Helper
def draw_box(x, y, w, h, title, subtitle="", fill="#ffffff", edge="#2b6cb0"):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35,rounding_size=1.1",
                         facecolor=fill, edgecolor=edge, linewidth=1.5, zorder=4)
    ax.add_patch(box)
    if subtitle:
        ax.text(x + w/2, y + h*0.66, title, ha="center", va="center",
                fontsize=8.8, fontweight="bold", color="#1a202c", zorder=5, parse_math=False)
        ax.text(x + w/2, y + h*0.28, subtitle, ha="center", va="center",
                fontsize=7.2, family="DejaVu Sans", color="#4a5568", zorder=5, parse_math=False)
    else:
        ax.text(x + w/2, y + h/2, title, ha="center", va="center",
                fontsize=8.8, fontweight="bold", color="#1a202c", zorder=5, parse_math=False)

# Arrow Helper
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle="-|>", color=color, lw=1.4, mutation_scale=12),
                zorder=3)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.0, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# 1. Three Clean Tier Bands
draw_band(72.0, 18.5, "TIER 3: COMPOSITE AGGREGATE, OVERLAY & SPATIO-TEMPORAL MONOIDS (PHASE 2 & 4)", "#ebf8ff", "#2b6cb0")
draw_band(48.0, 20.5, "TIER 2: TIME-INDEXED PARTITIONS (SHEAVES OVER I_k) & EVENT SETS", "#f0fff4", "#2f855a")
draw_band(3.0,  41.5, "TIER 1: SUBGRADE BASE SPACES, SHARED TIMELINE HORIZON & LOCAL FIBERS (PHASE 1)", "#f7fafc", "#4a5568")

# 2. Tier 3 Nodes
draw_box(18.0, 74.2, 32.0, 11.5, "Composite Inn Epoch Aggregate Σ(H_k)",
         "Coupled via FOL Implications & Bijection α", fill="#ffffff", edge="#2b6cb0")
draw_box(60.5, 74.2, 34.0, 11.5, "Spatio-Temporal Composition",
         "Spatial Pullback (Σ_A ⊕ Σ_B) & Epoch Gluing (Σ_H1 ⊗ Σ_H2)", fill="#ffffff", edge="#2b6cb0")

# 3. Tier 2 Nodes (Explicitly labeled as I_k ↦ Partition functions!)
draw_box(4.5,  50.5, 17.5, 13.0, "PricingUniverse (P_price)",
         "I_k ↦ Part(U_R × Pow(U_amen))", fill="#fffaf0", edge="#dd6b20")
draw_box(24.0, 50.5, 18.5, 13.0, "RoomPartition (P_R)",
         "I_k ↦ (Avail ⊔ Booked ⊔ OOO)", fill="#ffffff", edge="#2f855a")
draw_box(44.5, 50.5, 18.0, 13.0, "GuestPartition (P_G)",
         "I_k ↦ (Free ⊔ Res ⊔ In ⊔ Disp)", fill="#ffffff", edge="#2f855a")
draw_box(64.5, 50.5, 15.5, 13.0, "StaffPartition (P_S)",
         "I_k ↦ (OnDuty ⊔ OffDuty ⊔ Vac)", fill="#ffffff", edge="#2f855a")
draw_box(82.0, 50.5, 14.5, 13.0, "TransactionSet (T)",
         "Book ⊔ Ancil ⊔ Maint\n⊔ Purch ⊔ Pay (t ∈ H_k)", fill="#ffffff", edge="#2f855a")

# 4. Tier 1 Top Bar: Shared Timeline Horizon spanning across ALL time-indexed partitions!
draw_box(4.5, 34.2, 75.5, 6.2,
         "Shared Epoch Timeline Base H_k = [t_k, t_{k+1})  —  Half-Open Interval Algebra I_{H_k}  (Required Slice Index I_k)",
         fill="#edf2f7", edge="#2f855a")

# 5. Tier 1 Base Spaces & Local Fibers underneath the Timeline Bar
draw_box(4.5,  19.0, 17.5, 10.5, "Amenity Universe (U_amen)",
         "U_fixed ⊔ U_purch", fill="#fffaf0", edge="#c05621")

draw_box(24.0, 19.0, 18.5, 10.5, "Room Universe (U_R)",
         "Unit :Rooms (Base Space)", fill="#ffffff", edge="#2f855a")
draw_box(24.0, 5.0,  18.5, 10.0, "Room Fibers (κ, σ)",
         "RoomType κ & State σ", fill="#fffaf0", edge="#c05621")

draw_box(44.5, 19.0, 18.0, 10.5, "Guest Universe (U_G)",
         "Unit :Guests (Occupants)", fill="#ffffff", edge="#2b6cb0")

draw_box(64.5, 19.0, 15.5, 10.5, "Staff Universe (U_S)",
         "Unit :Staff (Zero PII)", fill="#ffffff", edge="#6b46c1")
draw_box(64.5, 5.0,  15.5, 10.0, "Staff Fiber (ρ, auth, w)",
         "Role (:Training), Auth, Rate", fill="#fffaf0", edge="#c05621")

# 6. Arrows showing BOTH Base Set AND Time Slice I_k are required!
# Local Fibers -> Base Spaces
draw_arrow(22.4, 24.2, 23.6, 24.2, "U_fixed", lx=0.0, ly=2.2, color="#c05621")
draw_arrow(33.2, 15.4, 33.2, 18.6, "κ, σ", lx=2.6, ly=0.0, color="#c05621")
draw_arrow(72.2, 15.4, 72.2, 18.6, "Fiber", lx=2.8, ly=0.0, color="#c05621")

# Base Spaces -> Timeline Bar (Crossing with I_k)
draw_arrow(13.2, 29.9, 13.2, 33.8, "U_amen", lx=-3.2, ly=0.0, color="#dd6b20")
draw_arrow(33.2, 29.9, 33.2, 33.8, "U_R", lx=2.4, ly=0.0, color="#2f855a")
draw_arrow(53.5, 29.9, 53.5, 33.8, "U_G", lx=2.4, ly=0.0, color="#2b6cb0")
draw_arrow(72.2, 29.9, 72.2, 33.8, "U_S", lx=2.4, ly=0.0, color="#6b46c1")

# Timeline Bar (I_k × Base) -> Tier 2 Time-Indexed Partitions
draw_arrow(13.2, 40.8, 13.2, 50.1, "I_k × Ω_price", lx=-4.5, ly=0.0, color="#dd6b20")
draw_arrow(33.2, 40.8, 33.2, 50.1, "I_k × U_R", lx=3.8, ly=0.0, color="#2f855a")
draw_arrow(53.5, 40.8, 53.5, 50.1, "I_k × U_G", lx=3.8, ly=0.0, color="#2b6cb0")
draw_arrow(72.2, 40.8, 72.2, 50.1, "I_k × U_S", lx=3.8, ly=0.0, color="#6b46c1")

# Tier 2 -> Tier 3 Composite Aggregate & Spatio-Temporal Monoids
draw_arrow(13.2, 63.9, 22.0, 73.8, "Sheaf Overlay", lx=-5.0, ly=0.8, color="#dd6b20")
draw_arrow(33.2, 63.9, 33.2, 73.8, "Conservation & α", lx=-4.8, ly=0.0)
draw_arrow(53.5, 63.9, 40.0, 73.8, "Bijection α", lx=2.8, ly=-0.3)
draw_arrow(72.2, 63.9, 46.0, 73.8, "Auth Gate", lx=4.2, ly=-0.3)
draw_arrow(89.2, 63.9, 50.4, 76.8, "Hold & Ancil", lx=6.8, ly=1.0)
draw_arrow(50.4, 80.0, 60.1, 80.0, "⊕ / ⊗", lx=0.0, ly=2.3)

out_path = pathlib.Path(__file__).resolve().parent / "inn_mathematical_universe.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
