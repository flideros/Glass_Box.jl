# ==============================================================================
# Glass_Box — Central Valley Nut Sorting, Packaging & QA Kernel (Elk Grove Plant)
# Exercises the full Phase 1 Subgrade: BitCivicSet, CompositeCivicSet,
# CivicFiber transitions/bundles, FOL (∀, ∃!, Bijection, Counterexamples),
# Three-Track Railroad (and_then + variadic combine_results) & Forensic DAG.
# ==============================================================================

using Dates

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("\n================================================================================")
println("   CENTRAL VALLEY NUT SORTING & PACKAGING KERNEL — ELK GROVE PLANT (FULL TRACE)")
println("================================================================================")

fixed_clock = () -> DateTime(2026, 12, 25, 11, 59, 0)
ledger = ActiveLedger(:Harvest2026_ElkGrovePlant; clock = fixed_clock)

# ------------------------------------------------------------------------------
# 1. Carrier Universes, BitCivicSets & Multi-Universe CompositeCivicSet Scope
# ------------------------------------------------------------------------------
U_Lots  = [:LOT_ALM_NP23, :LOT_WAL_CHANDLER, :LOT_PIST_KERMAN, :LOT_ALM_BUTTE]
U_SKUs  = [:SKU_1LB_RETAIL_TIN, :SKU_25LB_BULK_BOX, :SKU_TRAIL_MIX_POUCH]
U_Lines = [:LINE_A_ROAST, :LINE_B_BULK, :LINE_C_POUCH]

t_lots  = record!(ledger; source=:BoundaryGate, operation=:register_lots,
                  signage="U_Lots = {LOT_ALM_NP23, LOT_WAL_CHANDLER, LOT_PIST_KERMAN, LOT_ALM_BUTTE}",
                  note="Registered 4 incoming harvest silo lots at Elk Grove receiving")
t_lines = record!(ledger; source=:BoundaryGate, operation=:register_lines,
                  signage="U_Lines = {LINE_A_ROAST, LINE_B_BULK, LINE_C_POUCH}",
                  note="Registered 3 automated optical-sorting & packaging lines")

almond_lots  = BitCivicSet(U_Lots, [:LOT_ALM_NP23, :LOT_ALM_BUTTE]; label="AlmondLots")
treenut_lots = BitCivicSet(U_Lots, [:LOT_WAL_CHANDLER, :LOT_PIST_KERMAN]; label="SpecialtyNutLots")
all_lots_bit = civic_union(almond_lots, treenut_lots; ledger=ledger, parents=[t_lots]).value

plant_scope = CompositeCivicSet((all_lots_bit, FiniteCivicSet(U_SKUs; label="U_SKUs"),
                                 BitCivicSet(U_Lines, U_Lines; label="U_Lines"));
                                label="ElkGrovePlantScope")

println("\n--- [SECTION 1] PLANT UNIVERSES, BITMASKS & COMPOSITE AUDIT SCOPE ---")
println("  • Almond Silo Lots:        ", almond_lots, " -> ", collect(almond_lots))
println("  • Multi-Universe Scope:    ", plant_scope, " (Total distinct entities = ", civic_cardinality(plant_scope), ")")

# ------------------------------------------------------------------------------
# 2. External Fibers: Sanitation State Machine, Lab Telemetry & Exact Rationals (ℚ)
# ------------------------------------------------------------------------------
println("\n--- [SECTION 2] CIVIC FIBERS, SANITATION PROMOTION & UNIT ECONOMICS (ℚ) ---")

line_qa_0 = ConstantFiber{Symbol, Symbol}(:WashdownRequired; label="line_qa")
qa_res = promote_indexed(line_qa_0, U_Lines, :LINE_A_ROAST, :AllergenCleared; ledger=ledger, parents=[t_lines])
qa_res = set_fiber(qa_res.value, :LINE_B_BULK, :AllergenCleared; ledger=ledger, parents=[qa_res.token_id])
line_qa = qa_res.value

cleared_lines_res = civic_filter(l -> line_qa(l) == :AllergenCleared, BitCivicSet(U_Lines, U_Lines; label="U_Lines");
                                 label="line_qa(x) = AllergenCleared", ledger=ledger, parents=[qa_res.token_id])

supply_lbs   = IndexedFiber(U_Lots, [50_000, 30_000, 20_000, 40_000]; label="supply_lbs")
moisture_pct = IndexedFiber(U_Lots, [46//1000, 48//1000, 54//1000, 45//1000]; label="moisture_pct")
nut_variety  = IndexedFiber(U_Lots, [:Almond, :Walnut, :Pistachio, :Almond]; label="nut_variety")

sku_price    = IndexedFiber(U_SKUs, [650//100, 410//100, 575//100]; label="sku_price")
pkg_cost     = IndexedFiber(U_SKUs, [110//100,  25//100,  85//100]; label="pkg_cost")
demand_lbs   = IndexedFiber(U_SKUs, [28_000,   15_000,   12_000]; label="demand_lbs")
raw_cost_lb  = 320//100

net_margin_lb = DerivedFiber{Symbol, Rational{Int}}(
    sku -> sku_price(sku) - pkg_cost(sku) - raw_cost_lb;
    label="net_margin_lb"
)
sku_card = pair_fibers(net_margin_lb, demand_lbs; label="sku_economics")
almond_preimage = civic_preimage(nut_variety, all_lots_bit, FiniteCivicSet([:Almond]; label="{Almond}");
                                 ledger=ledger, parents=[t_lots])

println("  • Cleared Packaging Lines: ", collect(cleared_lines_res.value), " (LINE_C_POUCH still :WashdownRequired)")
println("  • Pre-Image of :Almond:    ", collect(almond_preimage.value))
for sku in U_SKUs
    m, d = sku_card(sku)
    println("  • ", rpad(sku, 22), " -> Margin: ", m, " (\$$(round(Float64(m), digits=2))/lb) | Demand: ", d, " lbs")
end

# ------------------------------------------------------------------------------
# 3. Formal FOL Invariants (∀ Moisture, ∀ Line QA, Bijective Line Routing, ∃! Lead)
# ------------------------------------------------------------------------------
println("\n--- [SECTION 3] FORMAL FOL PROOFS, RAILROAD MERGE & COUNTEREXAMPLES ---")

qc_moisture_law = ForAllFormula(:x, :CandidateLots,
    PredicateAtom(:le_max_moisture, FuncTerm(:moisture_pct, VarTerm(:x)), ConstTerm(:max_moisture))
)

sanitation_law = ForAllFormula(:l, :AssignedLines,
    EqualityAtom(FuncTerm(:line_qa, VarTerm(:l)), ConstTerm(:AllergenCleared))
)

line_bijection_law = bijective_formula(:route_line, :ActiveOrders, :ClearedLines)

qa_lead_law = ForAllFormula(:o, :ActiveOrders,
    ExistsUniqueFormula(:sup, :QASupervisors, EqualityAtom(FuncTerm(:order_sup, VarTerm(:o)), VarTerm(:sup)))
)

println("  • Law 1 (Moisture Spec):   ", qc_moisture_law)
println("  • Law 2 (Sanitation Gate): ", sanitation_law)
println("  • Law 3 (Line Bijection):  ", line_bijection_law)
println("  • Law 4 (Unique QA Lead):  ", qa_lead_law)

function execute_production_run(run_name::String, plan, parent_tid::UInt64)
    cand_lots  = FiniteCivicSet([plan.lot]; label="$(run_name)_Lot")
    ord_set    = FiniteCivicSet(collect(keys(plan.line_map)); label="$(run_name)_Orders")
    used_lines = FiniteCivicSet(collect(values(plan.line_map)); label="$(run_name)_Lines")

    env = (
        CandidateLots   = cand_lots,
        AssignedLines   = used_lines,
        ActiveOrders    = ord_set,
        ClearedLines    = cleared_lines_res.value,
        QASupervisors   = FiniteCivicSet([:SUP_GARCIA, :SUP_PATEL]; label="QASupervisors"),
        moisture_pct    = moisture_pct,
        max_moisture    = 50//1000,
        le_max_moisture = (m, cap) -> m <= cap,
        line_qa         = line_qa,
        AllergenCleared = :AllergenCleared,
        route_line      = DictFiber(plan.line_map; label="route_line"),
        order_sup       = DictFiber(plan.sup_map; label="order_sup")
    )

    r_moist = evaluate_with_ledger(qc_moisture_law, env; ledger=ledger, parents=[parent_tid],
                                   code=:MoistureSpecViolation, note="USDA 5.0% moisture check for $(plan.lot)")
    r_sanit = evaluate_with_ledger(sanitation_law, env; ledger=ledger, parents=[cleared_lines_res.token_id],
                                   code=:AllergenContaminationRisk, note="Allergen swab clearance check")
    r_sup   = evaluate_with_ledger(qa_lead_law, env; ledger=ledger, parents=[parent_tid],
                                   code=:QASupervisionViolation, note="Unique QA lead assignment check")

    fol_gate = combine_results(r_moist, r_sanit, r_sup) do _, pids
        Valid(true, pids[1])
    end

    return and_then(fol_gate) do _, gate_tid
        total_alloc = sum(lbs for (_, lbs) in plan.allocations)
        avail = supply_lbs(plan.lot)
        total_profit = sum(net_margin_lb(sku) * lbs for (sku, lbs) in plan.allocations)
        blended_margin = total_profit // total_alloc
        remaining_ratio = (avail - total_alloc) // avail

        warnings = Symbol[]
        notes = String[]
        if remaining_ratio < 20//100
            push!(warnings, :LowSiloReserve)
            push!(notes, "Remaining reserve $(round(Float64(remaining_ratio)*100, digits=1))% < 20% target")
        end

        summary = (run=run_name, lot=plan.lot, total_lbs=total_alloc, profit=total_profit, blended_margin=blended_margin)
        if !isempty(warnings)
            wid = record!(ledger; source=:CivicFiber, operation=:allocate_skus, status=:Warning,
                          parents=[gate_tid], signage="reserve_ratio ≥ 1//5", note=join(notes, "; "))
            return Warning(summary, warnings, join(notes, "; "), wid)
        end
        tid = record!(ledger; source=:CivicFiber, operation=:allocate_skus, status=:Valid,
                      parents=[gate_tid], signage="∑ alloc_lbs ≤ supply_lbs($(plan.lot))",
                      note="Committed $(total_alloc) lbs for $(run_name)")
        return Valid(summary, tid)
    end
end

plan_1 = (
    lot         = :LOT_ALM_NP23,
    allocations = [(:SKU_1LB_RETAIL_TIN, 28_000), (:SKU_25LB_BULK_BOX, 14_000)],
    line_map    = Dict(:ORD_01 => :LINE_A_ROAST, :ORD_02 => :LINE_B_BULK),
    sup_map     = Dict(:ORD_01 => :SUP_GARCIA, :ORD_02 => :SUP_PATEL)
)
res_1 = execute_production_run("Run1_Almond", plan_1, t_lots)

println("\n  • Run 1 Outcome (Almond Retail + Bulk):")
println("      ", res_1)
println("      Exact Profit: ", res_1.value.profit, " (\$$(Float64(res_1.value.profit))) | Blended Margin: ", res_1.value.blended_margin)

plan_2 = (
    lot         = :LOT_PIST_KERMAN,
    allocations = [(:SKU_TRAIL_MIX_POUCH, 10_000)],
    line_map    = Dict(:ORD_03 => :LINE_C_POUCH),
    sup_map     = Dict(:ORD_03 => :SUP_GARCIA)
)
res_2 = execute_production_run("Run2_Pistachio", plan_2, t_lots)

println("\n  • Run 2 Outcome (High-Moisture Pistachio + Uncleared Line C):")
println("      ", res_2)

# ------------------------------------------------------------------------------
# 4. Forensic Causal DAG Audit, NDJSON Replay, Lineage Tree & Pretty Tokens
# ------------------------------------------------------------------------------
println("\n--- [SECTION 4] FORENSIC CAUSAL DAG, PRETTY LEDGER & NDJSON STREAM ---")
println("  • DAG Structural Verification: ", verify_dag(ledger))
replayed_nut = import_ndjson(export_ndjson(ledger))
println("  • NDJSON Export -> Import:   ", length(replayed_nut.ordered_ids), " verified tokens")
println("  • Total Tokens: ", length(ledger.ordered_ids),
        " | Warnings: ", length(tokens_by_status(ledger, :Warning)),
        " | Violations: ", length(tokens_by_status(ledger, :Violation)))

println("\n  • Full Causal Lineage Tree for Run 2 Violation #$(Int(res_2.token_id)):")
println(lineage_trail(ledger, res_2.token_id, 2))

println("\n  • Pretty-Printed Provenance Tokens (Last 4 Audit Steps):")
for id in ledger.ordered_ids[end-3:end]
    show(stdout, MIME"text/plain"(), ledger.tokens[id])
    println("\n")
end

println("  • Compact Portable NDJSON Stream:")
for line in split(export_ndjson(ledger), "\n")
    println("    ", line)
end
