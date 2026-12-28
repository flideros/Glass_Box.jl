import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(13.8, 9.5), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title (Using Pow(...) instead of script 𝒫 for clean DejaVu Sans rendering)
ax.text(50, 96.6, "Federated Pricing Universe & Sheaf Overlay", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.5, "Product Partition over (U_R × Pow(U_amen)) Overlaid onto Inn Booked Slices Across Shared Horizon H",
        ha="center", va="center", fontsize=9.8, color="#4a5568", parse_math=False)

# Helper: Stage Band
def draw_band(y, h, title, subtitle, bg="#f8fafc", border="#cbd5e0"):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.2",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.5, title, ha="left", va="top",
            fontsize=9.2, fontweight="bold", color="#1a202c", zorder=2, parse_math=False)
    ax.text(96.5, y + h - 1.5, subtitle, ha="right", va="top",
            fontsize=8.0, style="italic", color="#4a5568", zorder=2, parse_math=False)

# Helper: Box (parse_math=False prevents $...$ currency pairs from triggering math-mode stripping)
def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0"):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3,rounding_size=1.0",
                         facecolor=fill, edgecolor=edge, linewidth=1.5, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.5, title, ha="center", va="top",
            fontsize=8.7, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.36, body, ha="center", va="center",
            fontsize=7.6, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

# Helper: Arrow
def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle="-|>", color=color, lw=1.4, mutation_scale=12),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.3, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.2", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# ---------------------------------------------------------
# TIER 1 (TOP): Independent Pricing Universe Σ_price
# ---------------------------------------------------------
draw_band(66.5, 24.0, "1. Independent Pricing Universe (Σ_price): Product Partition P_price",
          "Ω_price ⊆ Pow(U_R) × Pow(U_amen)  |  U_amen = U_fixed ⊔ U_purch", bg="#fffaf0", border="#ed8936")

draw_box(4.5, 68.5, 29.0, 17.5, "Cell C₁: Room + Fixed Amenities",
         "R₁ = {R101..R105}, M₁ = {:King}\nπ_rate([10, 13)) = $160 / night\nπ_rate([13, 15)) = $220 / night (Wknd)",
         fill="#ffffff", edge="#dd6b20")

draw_box(35.5, 68.5, 29.0, 17.5, "Cell C₂: Room + Purchasable Add-On",
         "R₂ = {R101..R105}, M₂ = {:King, :Crib}\nπ_rate([10, 13)) = $185 / night\nπ_rate([13, 15)) = $245 / night (Wknd)",
         fill="#ffffff", edge="#dd6b20")

draw_box(66.5, 68.5, 29.0, 17.5, "Cell C₃: Standalone Direct Sale",
         "R₃ = ∅  (No Room Required)\nM₃ = {:SpaPass, :BreakfastVoucher}\nπ_rate([10, 15)) = $65 / pass",
         fill="#ffffff", edge="#c05621")

# ---------------------------------------------------------
# TIER 2 (MIDDLE): Certified Inn Operational State Σ
# ---------------------------------------------------------
draw_band(36.5, 23.0, "2. Certified Inn Operational Universe (Σ): Occupied Slices & Realized Cash",
          "Zero Rack-Rate Pollution Inside RoomPartition or GuestPartition", bg="#f0fff4", border="#48bb78")

draw_box(4.5, 38.5, 43.0, 16.5, "Inn RoomPartition Booked Slices B(t)",
         "Stay Window [10, 15):  R101 ∈ B([10, 15))  (5 nights)\nAncillary Add-On:      R101 bound to {:Crib} on [10, 15)\nStandalone Sale:       G92 bought {:SpaPass} (room_opt = ∅)",
         fill="#ffffff", edge="#2f855a")

draw_box(52.5, 38.5, 43.0, 16.5, "Stratified TransactionSet (Realized Cash Paid)",
         "T_bookings:  tx #501 (R101, [10, 15))  Settled = $850\nT_ancillary: tx #502 (R101, {:Crib})   Settled = $100\nT_ancillary: tx #503 (∅, {:SpaPass})   Settled = $65",
         fill="#ffffff", edge="#2b6cb0")

# Arrows into Overlay
draw_arrow(32.0, 66.2, 42.0, 60.0, "Rate Slices π_rate(I_k)", lx=-8.5, ly=0.2, color="#dd6b20")
draw_arrow(68.0, 66.2, 58.0, 60.0, "Standalone Rates", lx=8.5, ly=0.2, color="#c05621")

# ---------------------------------------------------------
# TIER 3 (BOTTOM): Sheaf Pullback Overlay (Analysis Layer)
# ---------------------------------------------------------
draw_band(3.5, 26.0, "3. Sheaf Pullback Overlay (Σ_price ×_H Σ): Yield & Discount Leakage Analysis",
          "Refines Slice Boundaries [10, 13) ⊔ [13, 15) Only at Analysis Time", bg="#ebf8ff", border="#4299e1")

draw_box(4.5, 5.5, 44.0, 19.5, "Theoretical Rack Valuation (cata over Overlaid Slices)",
         "• Room + Crib [10, 13): 3 nights × $185 = $555\n"
         "• Room + Crib [13, 15): 2 nights × $245 = $490\n"
         "• Standalone SpaPass:   1 pass   × $65  = $65\n"
         "  Total Theoretical Rack Value          = $1,110",
         fill="#ffffff", edge="#2b6cb0")

draw_box(51.5, 5.5, 44.0, 19.5, "Realized Yield & Variance Audit (Zero Core Mutation)",
         "• Realized Settled Cash (T_book ⊔ T_ancil) = $1,015\n"
         "• Promotional Discount Leakage (Δ)         = -$95 (8.6%)\n"
         "• GAAP P&L uses $1,015 (Actuals); Yield uses $1,110 (Rack)\n"
         "• Operational Inn State Σ remains 100% untouched",
         fill="#ffffff", edge="#6b46c1")

draw_arrow(26.5, 36.2, 26.5, 30.0, "Occupied Slices", lx=-6.2, ly=0.2, color="#2f855a")
draw_arrow(73.5, 36.2, 73.5, 30.0, "Settled Actuals", lx=6.2, ly=0.2, color="#2b6cb0")

out_path = pathlib.Path(__file__).resolve().parent / "pricing_overlay.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
