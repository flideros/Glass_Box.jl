import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.5, 10.4), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Elk Grove Nut Sorting & QA Kernel: Causal DAG & Three-Track Railroad",
        ha="center", va="center", fontsize=15.0, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Operation-Boundary Provenance (Steps 1–5) Routing Through Valid, Warning & Violation Tracks",
        ha="center", va="center", fontsize=9.5, color="#4a5568", parse_math=False)

def draw_band(y, h, title, bg, border):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.2, title, ha="left", va="top",
            fontsize=8.3, fontweight="bold", color=border, zorder=2, parse_math=False)

def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", lw=1.5, title_size=8.3, body_size=6.5):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.32,rounding_size=1.0",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.1, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.37, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="-|>", ls="-"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.5, linestyle=ls, mutation_scale=11),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=6.6, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.16", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# STRATUM 1: Bedrock Boundary Gates
draw_band(74.5, 16.5, "STRATUM 1 (STEP 1): BOUNDARY INTAKE & MULTI-UNIVERSE SCOPE", "#ebf8ff", "#2b6cb0")

draw_box(4.0, 76.0, 28.0, 11.4, "Token #1: BoundaryGate.register_lots",
         "U_Lots = {LOT_ALM_NP23, LOT_WAL_CHANDLER,\n"
         "  LOT_PIST_KERMAN, LOT_ALM_BUTTE}\n"
         "Fibers: supply_lbs, moisture_pct (ℚ), nut_variety",
         fill="#ffffff", edge="#2b6cb0", lw=1.7)

draw_box(36.0, 76.0, 28.0, 11.4, "Token #2: BoundaryGate.register_lines",
         "U_Lines = {LINE_A_ROAST, LINE_B_BULK,\n"
         "  LINE_C_POUCH}\n"
         "Initial Fiber: line_qa = Constant(:WashdownRequired)",
         fill="#ffffff", edge="#2b6cb0", lw=1.7)

draw_box(68.0, 76.0, 28.0, 11.4, "CompositeCivicSet: ElkGrovePlantScope",
         "Zero-Copy Tuple: (U_Lots, U_SKUs, U_Lines)\n"
         "Exact SKU Margin (DerivedFiber ℚ):\n"
         "11//5 ($2.20), 13//20 ($0.65), 17//10 ($1.70)/lb",
         fill="#faf5ff", edge="#6b46c1", lw=1.5)

# STRATA 2-4: Set & Fiber Transformations
draw_band(49.5, 21.5, "STRATA 2–4 (STEPS 2–4): COPY-ON-WRITE SANITATION PROMOTION & ZFC FILTERS", "#f0fff4", "#2f855a")

draw_box(4.0, 51.0, 27.0, 16.5, "Tokens #3 & #7: Lot Sets & Pre-Image",
         "• #3 (Step 2): AlmondLots ∪ SpecialtyNutLots\n"
         "  -> BitCivicSet{Symbol} (4/4 lots)\n"
         "• #7 (Step 2): nut_variety⁻¹({:Almond})\n"
         "  -> [:LOT_ALM_NP23, :LOT_ALM_BUTTE]",
         fill="#ffffff", edge="#2f855a")

draw_box(35.0, 51.0, 30.0, 16.5, "Tokens #4 -> #5: Sanitation Promotion",
         "• #4 (Step 2): promote_indexed(line_qa,\n"
         "  :LINE_A_ROAST => :AllergenCleared)\n"
         "• #5 (Step 3): set_fiber(line_qa,\n"
         "  :LINE_B_BULK => :AllergenCleared)\n"
         "  (LINE_C_POUCH remains :WashdownRequired)",
         fill="#ffffff", edge="#c05621")

draw_box(69.0, 51.0, 27.0, 16.5, "Token #6 (Step 4): ClearedLines Filter",
         "civic_filter(l -> line_qa(l) == :AllergenCleared)\n"
         "• Result: [:LINE_A_ROAST, :LINE_B_BULK]\n"
         "• Lineage: #6 -> #5 -> #4 -> #2",
         fill="#ffffff", edge="#2f855a")

draw_arrow(17.5, 75.6, 17.5, 67.9, "parents: [1]", lx=-4.2, ly=0.0, color="#2f855a")
draw_arrow(50.0, 75.6, 50.0, 67.9, "parents: [2]", lx=-4.2, ly=0.0, color="#c05621")
draw_arrow(65.4, 59.2, 68.6, 59.2, "", color="#2f855a")

# STRATA 2-5: Explicit Three-Track Railroad (Valid | Warning | Violation)
draw_band(3.0, 42.5, "STRATA 2–5: THREE-TRACK RAILROAD EXECUTION (VALID  |  WARNING  |  VIOLATION)", "#edf2f7", "#4a5568")

# Track 1: Valid
draw_box(4.0, 5.2, 28.0, 36.2, "TRACK 1: VALID (Hard FOL Gates)",
         "Run 1 Parallel Gates (Tokens #8, #9, #10):\n"
         "• #8 (Step 2, Valid): Moisture 46//1000\n"
         "  ≤ 50//1000 USDA limit\n"
         "• #9 (Step 5, Valid): Lines A & B\n"
         "  verified :AllergenCleared\n"
         "• #10 (Step 2, Valid): Unique QA Lead (∃!)\n"
         "• Merged via variadic combine_results\n"
         "  -> feeds `and_then` allocation",
         fill="#f0fff4", edge="#2f855a", lw=1.9, title_size=8.4, body_size=6.4)

# Track 2: Warning
draw_box(36.0, 5.2, 28.0, 36.2, "TRACK 2: WARNING (Soft Thresholds)",
         "Run 1 Allocation Commits (Token #11):\n"
         "• Exact Profit: 70700//1 ($70,700.00)\n"
         "• Blended Margin: 101//60 $/lb\n"
         "• Soft Policy Crossed:\n"
         "  Remaining silo reserve = 16.0%\n"
         "  (< 20% target reserve_ratio ≥ 1//5)\n"
         "• Emits Warning(:LowSiloReserve)\n"
         "  while committing valid run",
         fill="#fffbeb", edge="#d69e2e", lw=1.9, title_size=8.4, body_size=6.4)

# Track 3: Violation
draw_box(68.0, 5.2, 28.0, 36.2, "TRACK 3: VIOLATION (Hard Halt)",
         "Run 2 Halts Immediately (#12 & #13):\n"
         "• #12 (Step 2, Violation):\n"
         "  Moisture 54//1000 > 50//1000\n"
         "  (counterexample: x = LOT_PIST_KERMAN)\n"
         "• #13 (Step 5, Violation):\n"
         "  LINE_C_POUCH unwashed\n"
         "  (counterexample: l = LINE_C_POUCH)\n"
         "• Zero inventory committed",
         fill="#fff5f5", edge="#c53030", lw=1.9, title_size=8.4, body_size=6.4)

# Arrows into the 3 tracks
draw_arrow(15.0, 50.6, 15.0, 41.8, "#8, #10", lx=-3.5, ly=0.0, color="#2f855a")
draw_arrow(76.0, 50.6, 24.0, 41.8, "#9 (Step 5)", lx=-11.5, ly=-1.3, color="#2f855a")
draw_arrow(32.4, 23.3, 35.6, 23.3, "and_then", lx=0.0, ly=2.2, color="#d69e2e")
draw_arrow(24.0, 50.6, 74.0, 41.8, "#12 (Step 2)", lx=11.5, ly=-1.3, color="#c53030")
draw_arrow(84.0, 50.6, 84.0, 41.8, "#13 (Step 5)", lx=4.5, ly=0.0, color="#c53030")

out_path = pathlib.Path(__file__).resolve().parent / "elk_grove_causal_dag.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
