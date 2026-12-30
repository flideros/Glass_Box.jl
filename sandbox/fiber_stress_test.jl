# ==============================================================================
# Glass_Box — CivicFiber Algebra, Multi-Universe PiecewiseFiber & Edge Stress Test
# Exercises all 5 fiber representations, copy-on-write transitions, domain
# introspection, algebraic bundle combinators, and FOL quantification.
# ==============================================================================

using Dates

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("\n================================================================================")
println("   GLASS_BOX CIVIC FIBER ALGEBRA & MULTI-UNIVERSE PIECEWISE STRESS TEST")
println("================================================================================")

fixed_clock = () -> DateTime(2026, 12, 25, 14, 30, 0)
ledger = ActiveLedger(:FiberAlgebra_StressTest; clock = fixed_clock)

t_boot = record!(ledger;
    source = :BoundaryGate,
    operation = :init_fiber_domains,
    signage = "U_Int = {1..4}, U_Str = {\"alpha\", \"beta\"}, U_Sym = {:UNIT_A, :UNIT_B}",
    note = "Initialized three disjoint typed base universes for fiber stress test"
)

# ------------------------------------------------------------------------------
# 1. ConstantFiber -> Auto-Promotion (DictFiber vs IndexedFiber) & Copy-On-Write
# ------------------------------------------------------------------------------
println("\n--- [PART 1] CONSTANT FIBER PROMOTION & COPY-ON-WRITE SNAPSHOTS ---")

f_const = ConstantFiber{Symbol, Symbol}(:Standby; label="unit_mode")
println("  1. Initial ConstantFiber:     ", f_const, " | f(:UNIT_A) = ", f_const(:UNIT_A))

# A. set_fiber without universe -> auto-promotes to sparse DictFiber with fallback
res_dict = set_fiber(f_const, :UNIT_A, :Online; ledger=ledger, parents=[t_boot])
f_sparse = res_dict.value
println("  2. Auto-Promoted DictFiber:   ", f_sparse, " | :UNIT_A => ", f_sparse(:UNIT_A), ", :UNIT_B => ", f_sparse(:UNIT_B))

# B. set_fiber with universe -> auto-promotes to dense IndexedFiber + copy-on-write chain
U_Sym = [:UNIT_A, :UNIT_B, :UNIT_C]
res_idx1 = set_fiber(f_const, :UNIT_A, :Online; universe=U_Sym, ledger=ledger, parents=[t_boot])
res_idx2 = set_fiber(res_idx1.value, :UNIT_B, :Calibrating; ledger=ledger, parents=[res_idx1.token_id])
f_dense  = res_idx2.value

println("  3. Promoted IndexedFiber:     ", f_dense, " | Values = ", [f_dense(u) for u in U_Sym])
println("  4. Snapshot Immutability:     f_const(:UNIT_A) = ", f_const(:UNIT_A),
        " | snap1(:UNIT_B) = ", res_idx1.value(:UNIT_B),
        " | snap2(:UNIT_B) = ", f_dense(:UNIT_B))

# ------------------------------------------------------------------------------
# 2. Domain Key Introspection (`has_fiber_key`) & Domain-Guarded `where_fiber`
# ------------------------------------------------------------------------------
println("\n--- [PART 2] DOMAIN KEY INTROSPECTION & SAFE `where_fiber` PULLBACKS ---")

partial_dict = DictFiber(Dict("alpha" => 10, "beta" => 25); label="str_weights")
online_units = where_fiber(f_dense, ==(:Online); label="unit_mode(u) = Online")

println("  1. IndexedFiber key checks:   has(:UNIT_A) = ", has_fiber_key(f_dense, :UNIT_A),
        " | has(:GHOST_UNIT) = ", has_fiber_key(f_dense, :GHOST_UNIT))
println("  2. Partial DictFiber checks:  has(\"alpha\") = ", has_fiber_key(partial_dict, "alpha"),
        " | has(\"gamma\") = ", has_fiber_key(partial_dict, "gamma"))
println("  3. Safe `where_fiber` probe:  :UNIT_A ∈ online = ", (:UNIT_A ∈ online_units),
        " | :GHOST_UNIT ∈ online = ", (:GHOST_UNIT ∈ online_units), " (no KeyError!)")

# ------------------------------------------------------------------------------
# 3. Algebraic Fiber Pipelines: `pair_fibers`, `compose_fibers`, `restrict_fiber`
# ------------------------------------------------------------------------------
println("\n--- [PART 3] ALGEBRAIC FIBER COMBINATORS (PAIR, COMPOSE, RESTRICT) ---")

U_Int     = [1, 2, 3, 4]
base_load = IndexedFiber(U_Int, [100, 250, 400, 150]; label="base_load")
scale_fac = DictFiber(Dict(2 => 2, 3 => 3), 1; label="scale_factor")

# DerivedFiber + pair_fibers + compose_fibers
effective_load = DerivedFiber{Int, Int}(i -> base_load(i) * scale_fac(i); label="effective_load")
load_bundle    = pair_fibers(base_load, effective_load; label="load_profile")
overload_flag  = compose_fibers(tup -> tup[2] > 500, load_bundle, Bool; label="is_overloaded")

for i in U_Int
    println("  • Node $i: profile = ", load_bundle(i), " | overloaded (>500) = ", overload_flag(i))
end

# Restrict fiber to a subset and verify DomainError outside boundary
active_nodes = BitCivicSet(U_Int, [1, 2]; label="ActiveNodes")
restricted_load = restrict_fiber(effective_load, active_nodes)
caught_domain_err = false
try
    restricted_load(3)
catch e
    global caught_domain_err = e isa DomainError
end
println("  • Restricted Fiber (ActiveNodes): node 2 => ", restricted_load(2),
        " | node 3 blocked by DomainError => ", caught_domain_err)

# ------------------------------------------------------------------------------
# 4. Multi-Universe `PiecewiseFiber` Over `CompositeCivicSet` + `FOL` Proof
# ------------------------------------------------------------------------------
println("\n--- [PART 4] MULTI-UNIVERSE `PiecewiseFiber` & `CompositeCivicSet` + `FOL` ---")

# Combine three completely distinct typed fibers into one coproduct PiecewiseFiber
pw_fiber = PiecewiseFiber((effective_load, partial_dict, f_dense); label="UnifiedTelemetry")

# Matching multi-universe CompositeCivicSet scope
multi_scope = CompositeCivicSet((
    BitCivicSet(U_Int, [1, 2]; label="SubInts"),
    FiniteCivicSet(["alpha", "beta"]; label="SubStrs"),
    FiniteCivicSet([:UNIT_A, :UNIT_B]; label="SubSyms")
); label="MultiDomainScope")

println("  1. PiecewiseFiber Summary:    ", pw_fiber)
println("  2. Heterogeneous Lookups:     pw(2) => ", pw_fiber(2),
        " | pw(\"beta\") => ", pw_fiber("beta"),
        " | pw(:UNIT_B) => ", pw_fiber(:UNIT_B))

# Copy-on-write update through PiecewiseFiber routes automatically to the matching child fiber
pw_updated = set_fiber(pw_fiber, "alpha", 99; ledger=ledger, parents=[res_idx2.token_id]).value
println("  3. Piecewise Copy-On-Write:   pw_updated(\"alpha\") => ", pw_updated("alpha"),
        " | original pw(\"alpha\") => ", pw_fiber("alpha"))

# Restrict PiecewiseFiber directly with a CompositeCivicSet
pw_restricted = restrict_fiber(pw_updated, multi_scope)
println("  4. Composite Restriction:     pw_restricted(1) => ", pw_restricted(1),
        " | pw_restricted(:UNIT_A) => ", pw_restricted(:UNIT_A))

# Universal FOL proof across all 6 heterogeneous entities in `MultiDomainScope`
telemetry_law = ForAllFormula(:x, :Scope, PredicateAtom(:valid_reading, VarTerm(:x)))
res_law = evaluate_with_ledger(
    telemetry_law,
    (Scope = multi_scope, valid_reading = x -> pw_restricted(x) !== nothing);
    ledger = ledger,
    parents = [res_idx2.token_id],
    note = "Verified multi-universe PiecewiseFiber telemetry across Int, String, and Symbol domains"
)
println("  5. Multi-Universe FOL Proof:  ", res_law)

# ------------------------------------------------------------------------------
# 5. Forensic Causal DAG Summary, Variadic Merge, Lineage Tree & Pretty Tokens
# ------------------------------------------------------------------------------
merged_audit = combine_results(res_dict, res_idx2, res_law) do _, pids
        tid = record!(ledger; source=:CivicFiber, operation=:certify_fiber_suite,
                      parents=pids, signage="DictFiber ∧ IndexedFiber ∧ PiecewiseFOL",
                      note="Certified all 3 fiber tracks in parallel")
        return Valid(true, tid)
end

replayed_fiber = import_ndjson(export_ndjson(ledger))

println("\n--- [PART 5] CAUSAL DAG VERIFICATION, LINEAGE TREE & PRETTY TOKENS ---")
println("  • Total Operations Audited: ", length(ledger.ordered_ids))
println("  • DAG Structural Integrity: ", verify_dag(ledger))
println("  • NDJSON Export -> Import:  ", length(replayed_fiber.ordered_ids), " verified tokens")
println("  • Variadic 3-Way Merge:     ", merged_audit)

println("\n  • Full Causal Lineage Tree (Token #$(Int(merged_audit.token_id))):")
println(lineage_trail(ledger, merged_audit.token_id, 2))

println("\n  • Pretty-Printed Ledger Trace:")
print_ledger(ledger)


