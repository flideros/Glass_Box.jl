# ==============================================================================
# Glass_Box.jl — Phase 2: Structural Fill
# Showcase: sandbox/bags_showcase.jl
#
# Demonstrates four applications of semiring-valued multisets & Subgrade hooks:
#   1. Battery 3-Pack Conservation (1//3 drift test), DictFiber & FOL Proof
#   2. Inn Consumable Rates, Bottleneck Runway & FOL Counterexample Gate
#   3. Petri-Net Room Turnover Workflow, Causal Lineage Trail & NDJSON Replay
#   4. Prime-Factorization Lattice (GCD, LCM, Product & Divisibility)
# ==============================================================================

using Test
include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("==================================================================")
println("  Glass_Box.jl — Bags.jl Multiset & Subgrade Integration Showcase")
println("==================================================================")

# ------------------------------------------------------------------------------
# 1. Battery 3-Pack Conservation (True 1//3 Drift Case) + CivicFiber & FOL Proof
# ------------------------------------------------------------------------------
println("\n[1] Battery 3-Pack Conservation (1//3 Drift) & Subgrade Fiber/FOL Proof")
# Why Rational{Int} matters: 10.0 - (3.0 + 1/3) in Float64 suffers binary drift,
# whereas CivicBag{Symbol, Rational{Int}} stays exact (20//3 boxes = 20 cells).
packs_init = CivicBag{Symbol, Rational{Int}}([:AAA_3pack => 10//1]; label="StartPacks")
packs_used = CivicBag{Symbol, Rational{Int}}([:AAA_3pack => 3//1 + 1//3]; label="UsedPacks")
packs_rem  = setdiff(packs_init, packs_used)

# Equivalent physical drawer: 6 unopened 3-packs + 2 loose cells
mixed_drawer = CivicBag([:AAA_3pack => 6, :AAA_cell => 2]; label="DrawerStock")

# Subgrade CivicFiber projecting each SKU to its physical cell count
cells_per_sku = DictFiber(Dict(:AAA_3pack => 3, :AAA_cell => 1); label="cells_per_sku")
cells_from_packs  = Int(bag_fold(cells_per_sku, packs_rem))
cells_from_drawer = bag_fold(cells_per_sku, mixed_drawer)

# Verify unit conservation & positive drawer stock via Phase 1 FOL.jl
law_drawer = ForAllFormula(:sku, :DrawerSupp,
    PredicateAtom(:geq, FuncTerm(:qty, VarTerm(:sku)), ConstTerm(:min_qty)))
@test evaluate(law_drawer,
    (DrawerSupp=support(mixed_drawer), qty=multiplicity_fiber(mixed_drawer), geq=(>=), min_qty=1)) == true
@test multiplicity(packs_rem, :AAA_3pack) == 20//3
@test cells_from_packs == cells_from_drawer == 20

println("  • Rational pack view : 10 - (3 + 1//3) = $(packs_rem) -> $(cells_from_packs) cells")
println("  • Mixed-SKU drawer   : $(mixed_drawer) [supp::$(typeof(support(mixed_drawer)))]")
println("  • Fiber projection   : $(typeof(cells_per_sku)) -> bag_fold = $(cells_from_drawer) cells (FOL verified)")

# ------------------------------------------------------------------------------
# 2. Inn Consumables: Exact Per-Night Rate, Runway & FOL Shortfall Witness
# ------------------------------------------------------------------------------
println("\n[2] Inn Consumable Rates, Bottleneck Runway & FOL Stock Audit")
observed_6_nights = CivicBag([:bath_towel => 15, :coffee_pod => 20, :shampoo => 3]; label="Observed6Nights")
rate_per_night    = (1//6) * observed_6_nights  # CivicBag{Symbol, Rational{Int}}

closet_stock  = CivicBag([:bath_towel => 40, :coffee_pod => 42, :shampoo => 15]; label="LinenCloset")
runway_nights = max_kits(closet_stock, rate_per_night)
demand_14_nights = 14 * rate_per_night

# Bridge Bags -> Subgrade CivicSet & BagMultiplicityFiber for FOL verification
U_consumables = FiniteCivicSet([:bath_towel, :coffee_pod, :shampoo]; label="ConsumableSKUs")
stock_fiber   = multiplicity_fiber(closet_stock; label="stock")
demand_fiber  = multiplicity_fiber(demand_14_nights; label="demand_14n")

coverage_law = ForAllFormula(:sku, :U,
    PredicateAtom(:leq, FuncTerm(:demand, VarTerm(:sku)), FuncTerm(:stock, VarTerm(:sku))))
fol_res = evaluate_with_ledger(coverage_law,
    (U=U_consumables, demand=demand_fiber, stock=stock_fiber, leq=(<=)))

@test fol_res isa Violation
println("  • Per-night usage rate : $(rate_per_night)")
println("  • Closet runway        : $(runway_nights) room-nights ($(float(runway_nights)) nights)")
println("  • 14-night FOL audit   : $(typeof(fol_res)) -> $(fol_res.message)")

# ------------------------------------------------------------------------------
# 3. Petri-Net Room Turnover Workflow, Causal Lineage & NDJSON Replay
# ------------------------------------------------------------------------------
println("\n[3] Petri-Net Room Turnover Workflow & Causal Ledger Lineage")
ledger = ActiveLedger(:HousekeepingPetri)

r_init = civic_bag([:dirty_room => 1, :clean_towel => 4, :coffee_pod => 2];
                   ledger=ledger, label="Room101_PreTurnover")
pre_rule  = CivicBag([:dirty_room => 1, :clean_towel => 4, :coffee_pod => 2]; label="TurnoverPre")
post_rule = CivicBag([:ready_room => 1, :soiled_towel => 4]; label="TurnoverPost")

r_turn1 = fire_transition(r_init.value, pre_rule, post_rule;
                          ledger=ledger, parents=[r_init.token_id],
                          label="Room101_Ready", note="Completed Room 101 housekeeping turnover")
r_turn2 = fire_transition(r_turn1.value, pre_rule, post_rule;
                          ledger=ledger, parents=[r_turn1.token_id],
                          note="Duplicate turnover attempt")

@test r_turn1 isa Valid && r_turn2 isa Violation
@test verify_dag(ledger)
trail = lineage_trail(ledger, r_turn2.token_id)
@test occursin("fire_transition", trail)

ndjson_text = export_ndjson(ledger)
@test length(import_ndjson(ndjson_text).tokens) == 3
println("  • Turnover #1 (Valid)     : $(r_turn1)")
println("  • Turnover #2 (Violation) : $(r_turn2)\n")
print_ledger(ledger)

# ------------------------------------------------------------------------------
# 4. Prime-Factorization Lattice (GCD, LCM, Product & Divisibility)
# ------------------------------------------------------------------------------
println("\n[4] Prime-Factorization Lattice: 360 (2³·3²·5) & 150 (2·3·5²)")
f360 = CivicBag([2 => 3, 3 => 2, 5 => 1]; label="360")
f150 = CivicBag([2 => 1, 3 => 1, 5 => 2]; label="150")
to_int(B::CivicBag{Int, Int}) = prod(p^e for (p, e) in B.counts; init=1)

b_gcd  = f360 ∩ f150  # meet (min) -> 2^1 * 3^1 * 5^1 = 30
b_lcm  = f360 ∪ f150  # join (max) -> 2^3 * 3^2 * 5^2 = 1800
b_prod = f360 + f150  # sum  (+)   -> 2^4 * 3^3 * 5^3 = 54,000

@test to_int(b_gcd)  == gcd(360, 150) == 30
@test to_int(b_lcm)  == lcm(360, 150) == 1800
@test to_int(b_prod) == 360 * 150     == 54_000
@test is_subbag(b_gcd, f360) && is_subbag(f360, b_lcm)
println("  • gcd(360, 150) via ∩ : $(b_gcd) = $(to_int(b_gcd))")
println("  • lcm(360, 150) via ∪ : $(b_lcm) = $(to_int(b_lcm))")
println("  • 360 × 150     via + : $(b_prod) = $(to_int(b_prod))")
println("==================================================================")
