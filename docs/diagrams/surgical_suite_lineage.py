import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.5, 10.4), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Surgical Suite & Shift Operations: Multi-Universe Fibers, Three-Track Railroad & 8-Step Lineage",
        ha="center", va="center", fontsize=14.4, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "CompositeCivicSet + PiecewiseFiber + RestrictedFiber + Single & Multi-Variable FOL Counterexamples",
        ha="center", va="center", fontsize=9.4, color="#4a5568", parse_math=False)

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

# STRATUM 1: Bedrock Universes & Multi-Universe Scope
draw_band(74.5, 16.5, "STRATUM 1 (STEP 1): BOUNDARY UNIVERSES & ZERO-COPY COMPOSITE SCOPE", "#ebf8ff", "#2b6cb0")

draw_box(4.0, 76.0, 28.0, 11.4, "Token #1: BoundaryGate (U_OR)",
         "U_OR = {OR_1 .. OR_6} (BitCivicSet)\n"
         "Subsets: CardiacORs, NeuroORs, Complement\n"
         "Initial Fiber: Constant(:NeedsSterilization)",
         fill="#ffffff", edge="#2b6cb0", lw=1.7)

draw_box(36.0, 76.0, 28.0, 11.4, "Token #2: BoundaryGate (U_Staff)",
         "U_Staff = {DR_CHEN .. TECH_DIAZ}\n"
         "Fibers: Indexed(role) -> Dict(rate) -> Derived(wage)\n"
         "Paired: staff_profile(:DR_PATEL) = (:Anest, 400//1)",
         fill="#ffffff", edge="#2b6cb0", lw=1.7)

draw_box(68.0, 76.0, 28.0, 11.4, "CompositeCivicSet & PiecewiseFiber",
         "• WingScope = Composite(U_OR, U_Staff) [12 entities]\n"
         "• WingTelemetry = Piecewise(or_status, staff_role)\n"
         "• RestrictedFiber: has(:OR_1)=true, has(:OR_4)=false",
         fill="#faf5ff", edge="#6b46c1", lw=1.6)

# STRATA 2-5: Sterilization Chain & Domain Pullbacks
draw_band(49.5, 21.5, "STRATA 2–5 (STEPS 2–5): STERILIZATION TRANSITION CHAIN & PRE-IMAGE PULLBACKS", "#f0fff4", "#2f855a")

draw_box(4.0, 51.0, 32.0, 16.5, "Tokens #11 -> #12 -> #13 (Steps 2–4)",
         "Copy-On-Write Sterilization Chain on `or_status`:\n"
         "• #11 (Step 2): promote_indexed(:OR_1 => :SterileReady)\n"
         "• #12 (Step 3): set_fiber(:OR_2 => :SterileReady)\n"
         "• #13 (Step 4): set_fiber(:OR_3 => :SterileReady)",
         fill="#ffffff", edge="#c05621")

draw_box(39.0, 51.0, 27.0, 16.5, "Token #14 (Step 5): SterileORs Filter",
         "civic_filter(r -> or_status(r) == :SterileReady)\n"
         "• Result: [:OR_1, :OR_2, :OR_3]\n"
         "• OR_4 .. OR_6 remain :NeedsSterilization",
         fill="#ffffff", edge="#2f855a")

draw_box(69.0, 51.0, 27.0, 16.5, "Token #16 (Step 2): Anesthesiologists",
         "civic_preimage(staff_role, {:Anesthesiologist})\n"
         "• Result: [:DR_PATEL, :DR_OKAFOR]\n"
         "• Guard #9: Pow(U_OR) blocked (|U_OR|=6 > 4)",
         fill="#ffffff", edge="#2f855a")

draw_arrow(18.0, 75.6, 18.0, 67.9, "parents: [1]", lx=-4.2, ly=0.0, color="#c05621")
draw_arrow(36.4, 59.2, 38.6, 59.2, "", color="#2f855a")
draw_arrow(56.0, 75.6, 78.0, 67.9, "parents: [2]", lx=4.8, ly=0.0, color="#2f855a")

# STRATA 3-8: Explicit Three-Track Railroad (Valid | Warning | Violation)
draw_band(3.0, 42.5, "STRATA 3–8: THREE-TRACK RAILROAD EXECUTION (VALID  |  WARNING  |  VIOLATION)", "#edf2f7", "#4a5568")

# Track 1: Valid
draw_box(4.0, 5.2, 28.0, 36.2, "TRACK 1: VALID (Morning FOL Gates)",
         "Scenario A (3 Cases -> OR_1, OR_2, OR_3):\n"
         "• #17 (Step 6, Valid): Bijective OR mapping\n"
         "• #18 (Step 3, Valid): Unique Anesthesiologist (∃!)\n"
         "• #19 (Step 6, Valid): All assigned ORs sterile\n"
         "• Merged via variadic combine_results\n"
         "  (parents: [17, 18, 19])",
         fill="#f0fff4", edge="#2f855a", lw=1.9, title_size=8.4, body_size=6.4)

# Track 2: Warning
draw_box(36.0, 5.2, 28.0, 36.2, "TRACK 2: WARNING (Zero Trauma Buffer)",
         "Scenario A Commits With Advisory (#20, Step 7):\n"
         "• All 3 sterile ORs booked (spare_ors == 0)\n"
         "• Emits Warning(:ScheduleCommitted,\n"
         "  warnings=[:ZeroTraumaReserve])\n"
         "• Preserves full multi-parent lineage\n"
         "  back to Steps 1..6",
         fill="#fffbeb", edge="#d69e2e", lw=1.9, title_size=8.4, body_size=6.4)

# Track 3: Violation
draw_box(68.0, 5.2, 28.0, 36.2, "TRACK 3: VIOLATION (Single & Pair Witnesses)",
         "Scenarios B & C Halt Immediately (Step 8):\n"
         "• #21 (:UnsterileSuiteViolation):\n"
         "  CASE_104 -> OR_4 (:NeedsSterilization)\n"
         "  counterexample: c = CASE_104\n"
         "• #22 (:DoubleBookedSuiteViolation):\n"
         "  CASE_101 & CASE_104 -> OR_1\n"
         "  counterexample: x = CASE_101, y = CASE_104",
         fill="#fff5f5", edge="#c53030", lw=1.9, title_size=8.4, body_size=6.4)

# Arrows into the 3 tracks
draw_arrow(46.0, 50.6, 17.0, 41.8, "#17, #19 (Step 6)", lx=-8.5, ly=-1.2, color="#2f855a")
draw_arrow(78.0, 50.6, 26.0, 41.8, "#18 (Step 3)", lx=9.5, ly=-1.2, color="#2f855a")
draw_arrow(32.4, 23.3, 35.6, 23.3, "3-way merge", lx=0.0, ly=2.2, color="#d69e2e")
draw_arrow(64.4, 23.3, 67.6, 23.3, "parents: [20]", lx=0.0, ly=2.2, color="#c53030")

out_path = pathlib.Path(__file__).resolve().parent / "surgical_suite_lineage.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
