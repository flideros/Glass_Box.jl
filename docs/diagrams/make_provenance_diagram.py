import pathlib
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

fig, ax = plt.subplots(figsize=(15.0, 10.2), dpi=300)
ax.set_xlim(0, 100)
ax.set_ylim(0, 100)
ax.axis("off")

# Title
ax.text(50, 96.8, "Operation-Level Provenance & Three-Track Railroad Architecture", ha="center", va="center",
        fontsize=15.5, fontweight="bold", color="#1a2530", parse_math=False)
ax.text(50, 93.8, "Self-Citing Causal DAG Tokens (4-Cluster Schema), ActiveLedger Default & Valid / Warning / Violation Composition",
        ha="center", va="center", fontsize=9.5, color="#4a5568", parse_math=False)

def draw_band(y, h, title, bg, border):
    band = FancyBboxPatch((2, y), 96, h, boxstyle="round,pad=0.5,rounding_size=1.4",
                          facecolor=bg, edgecolor=border, linewidth=1.2, zorder=1)
    ax.add_patch(band)
    ax.text(3.5, y + h - 1.3, title, ha="left", va="top",
            fontsize=8.4, fontweight="bold", color=border, zorder=2, parse_math=False)

def draw_box(x, y, w, h, title, body, fill="#ffffff", edge="#2b6cb0", lw=1.5, title_size=8.8, body_size=6.9):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.35,rounding_size=1.1",
                         facecolor=fill, edgecolor=edge, linewidth=lw, zorder=3)
    ax.add_patch(box)
    ax.text(x + w/2, y + h - 1.3, title, ha="center", va="top",
            fontsize=title_size, fontweight="bold", color="#1a202c", zorder=4, parse_math=False)
    ax.text(x + w/2, y + h*0.38, body, ha="center", va="center",
            fontsize=body_size, family="DejaVu Sans", color="#1a202c", zorder=4, parse_math=False)

def draw_arrow(x1, y1, x2, y2, label="", lx=0, ly=0, color="#2d3748", style="-|>", ls="-"):
    ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle=style, color=color, lw=1.45, linestyle=ls, mutation_scale=12),
                zorder=5)
    if label:
        ax.text((x1+x2)/2 + lx, (y1+y2)/2 + ly, label, ha="center", va="center",
                fontsize=7.0, fontweight="bold", color="#1a202c",
                bbox=dict(boxstyle="round,pad=0.18", facecolor="#ffffff", edgecolor="#cbd5e0", lw=0.8),
                zorder=6, parse_math=False)

# TOP LAYER: 4-Cluster ProvenanceToken Schema
draw_band(68.5, 22.5, "1. IMMUTABLE PROVENANCE TOKEN (4-CLUSTER EXPRESSIVE SCHEMA — EMITTED PER OPERATION)", "#ebf8ff", "#2b6cb0")

draw_box(4.0, 70.2, 21.0, 16.2, "Cluster 1: Identity & Scope",
         "• id::UInt64 (monotonic DAG ID)\n"
         "• epoch_id::Symbol\n"
         "  (fiscal / spatial boundary)\n"
         "• timestamp::DateTime (UTC)\n"
         "• Verified: child.ts >= parent.ts",
         fill="#ffffff", edge="#2b6cb0", lw=1.6)

draw_box(27.0, 70.2, 21.5, 16.2, "Cluster 2: Action & Verdict",
         "• source::Symbol\n"
         "  (:CivicSet, :FOL, :CivicFiber)\n"
         "• operation::Symbol\n"
         "• status::Symbol\n"
         "  (:Valid | :Warning | :Violation)",
         fill="#ffffff", edge="#2b6cb0", lw=1.6)

draw_box(50.5, 70.2, 22.0, 16.2, "Cluster 3: Causal Genealogy",
         "• step::Int (topological depth:\n"
         "  1 = root; 1 + max(parent.step))\n"
         "• parents::Vector{UInt64}\n"
         "  (defensively copied parent IDs;\n"
         "  acyclic pid < tok.id)",
         fill="#faf5ff", edge="#6b46c1", lw=1.6)

draw_box(74.5, 70.2, 21.5, 16.2, "Cluster 4: Signage & Note",
         "• signage::String\n"
         "  (frozen FOL formula or set law:\n"
         "  ∀r ∈ Booked.(σ(r) = Ready))\n"
         "• note::String + counterexample\n"
         "  witnesses",
         fill="#fffaf0", edge="#c05621", lw=1.6)

# MIDDLE LAYER
draw_band(36.0, 28.5, "2. OPERATION-BOUNDARY LEDGER DISPATCH (record!(ledger; ...))", "#f0fff4", "#2f855a")

draw_box(4.0, 38.0, 56.0, 22.0, "ActiveLedger (Default Operational Heartbeat)",
         "• Always-On Production Mode: Every set op, fiber transition & FOL proof records 1 token\n"
         "• DAG & Chronology Verification: Enforces pid < tok.id, step depth & UTC timestamp order\n"
         "• Lossless NDJSON Round-Trip: export_ndjson & import_ndjson replay & verify DAGs\n"
         "• Zero Per-Element Loop Bloat: 1 token per operation, never per iterated item",
         fill="#ffffff", edge="#2f855a", lw=2.0)

draw_box(63.5, 38.0, 32.5, 22.0, "NullLedger (Speculative Fast Path)",
         "• Explicit Opt-In Only: Used for Monte Carlo\n"
         "  solvers, hypothetical searches & sweeps\n"
         "• Compile-Time Elimination: record!(::NullLedger)\n"
         "  compiles away to 0 bytes / 0 CPU cycles\n"
         "• Winning proposal commits via ActiveLedger",
         fill="#fff5f5", edge="#c53030", lw=1.4)

draw_arrow(32.0, 60.4, 38.0, 69.8, "Emits 1 Token / Op", lx=-5.0, ly=0.0, color="#2f855a")
draw_arrow(79.5, 60.4, 65.0, 69.8, "0-Byte No-Op", lx=4.8, ly=0.0, color="#c53030", ls="--")

# BOTTOM LAYER
draw_band(3.0, 29.0, "3. THREE-TRACK RAILROAD COMPOSITION & PORTABLE FORENSIC OUTPUTS", "#faf5ff", "#6b46c1")

draw_box(4.0, 4.8, 30.0, 22.2, "Three-Track Railroad (CivicResult{T})",
         "• Valid{T}(value, token_id): All axioms & policies hold\n"
         "• Warning{T}(value, warnings, msg, token_id):\n"
         "  Hard axioms hold; soft threshold crossed\n"
         "• Violation(code, msg, signage, token_id):\n"
         "  Halts immediately with counterexample witness",
         fill="#ffffff", edge="#6b46c1")

draw_box(36.5, 4.8, 29.0, 22.2, "Sequential & Variadic Composition",
         "• and_then: Chains sequential steps & accumulates\n"
         "  warnings forward\n"
         "• combine_results(f, r1, r2, r3, ...): Merges 2+\n"
         "  parallel branches, preserves all parent IDs &\n"
         "  warnings, or halts on first Violation",
         fill="#ffffff", edge="#dd6b20")

draw_box(68.0, 4.8, 28.0, 22.2, "Causal Queries & Portable NDJSON",
         "• root_sources(led, id): Extracts Step-1 origins\n"
         "• lineage_trail(led, id; max_depth=32): Renders\n"
         "  bounded causal load-path tree\n"
         "• export_ndjson / import_ndjson: Portable\n"
         "  verified JSON stream (Julia/F#/Rust/AI)",
         fill="#ffffff", edge="#2b6cb0")

draw_arrow(19.0, 27.4, 22.0, 37.6, "Carries token_id", lx=-4.8, ly=0.0, color="#6b46c1", style="<|-|>")
draw_arrow(51.0, 27.4, 42.0, 37.6, "Chains Parents", lx=-4.8, ly=0.0, color="#dd6b20", style="<|-|>")
draw_arrow(82.0, 27.4, 54.0, 37.6, "Queries & Exports", lx=5.8, ly=0.0, color="#2b6cb0", style="<|-|>")

out_path = pathlib.Path(__file__).resolve().parent / "provenance_ledger_architecture.png"
plt.tight_layout()
plt.savefig(out_path, dpi=300, bbox_inches="tight")
print(f"Saved: {out_path}")
