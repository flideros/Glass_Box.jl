# ==============================================================================
# Glass_Box — Abstract Set Type Matrix & Cross-Type (Int / String) Stress Test
# Exercises all 4x4 trait dispatch combinations and heterogeneous Int/String maps
# ==============================================================================

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("\n================================================================================")
println("   GLASS_BOX SET COMBINATORICS MATRIX & CROSS-TYPE (INT / STRING) STRESS TEST")
println("================================================================================")

ledger = ActiveLedger(:SetMatrix_StressTest)

# ------------------------------------------------------------------------------
# 1. Construct All 5 Generic Set Representations (Including CompositeCivicSet)
# ------------------------------------------------------------------------------
U_Int = collect(1:20)

S_fin  = FiniteCivicSet([2, 4, 6, 8]; label="Fin_Evens")
S_bit  = BitCivicSet(U_Int, [1, 2, 3, 4, 5]; label="Bit_1to5")
S_pred = PredicateSet{Int}(x -> x % 3 == 0, "MultOf3")
S_inf  = InfiniteGeneratorSet{Int}(x -> x >= 1, "ℕ")
S_comp = CompositeCivicSet((FiniteCivicSet([2, 3]; label="Sub23"), FiniteCivicSet(["tag"]; label="SubTag")); label="Comp_23Tag")

sets_all = [S_fin, S_bit, S_pred, S_inf, S_comp]

println("\n--- [PART 1] 5 × 5 PAIRWISE TRAIT DISPATCH MATRIX (100 OPERATOR PATHS) ---")
println("  Legend: Fin = FiniteCivicSet | Bit = BitCivicSet | Pred = PredicateSet | Inf = InfiniteGeneratorSet | Comp = CompositeCivicSet\n")

for A in sets_all
    for B in sets_all
        u_res = civic_union(A, B; ledger=ledger).value
        i_res = civic_intersect(A, B; ledger=ledger).value
        d_res = civic_setdiff(A, B; ledger=ledger).value
        s_res = civic_symdiff(A, B; ledger=ledger).value

        # Probe element `3` and `4` across every resulting set
        probe = (3 ∈ u_res, 4 ∈ i_res, 2 ∈ d_res, 3 ∈ s_res)
        println("  ", rpad(A.label, 11), " op ", rpad(B.label, 11),
                " => ∪: ", rpad(nameof(typeof(u_res)), 18),
                " | ∩: ", rpad(nameof(typeof(i_res)), 18),
                " | \\: ", rpad(nameof(typeof(d_res)), 18),
                " | Probe(3∈∪,4∈∩,2∈\\,3∈△) = ", probe)
    end
end

# ------------------------------------------------------------------------------
# 2. Cross-Type (Int & String) Composition & Explicit Heterogeneous ZFC Sets
# ------------------------------------------------------------------------------
println("\n--- [PART 2] CROSS-TYPE COMPOSITION (Int64 × String) & HETEROGENEOUS {Any} ---")

S_str_fin  = FiniteCivicSet(["alpha", "beta", "gamma"]; label="Fin_Tags")
S_str_bit  = BitCivicSet(["alpha", "beta", "gamma", "delta"], ["beta", "delta"]; label="Bit_Tags")
S_str_pred = PredicateSet{String}(s -> startswith(s, "a") || endswith(s, "a"), "StartsOrEndsWithA")

# A. Strict {T} domain guard blocks accidental Int ∪ String at dispatch
caught_type_mismatch = false
try
    civic_union(S_fin, S_str_fin; ledger=ledger)
    catch e
    global caught_type_mismatch = e isa MethodError
end
println("  1. Strict {T} Domain Guard (Int ∪ String blocked by MethodError): ", caught_type_mismatch)

# B. Explicit Heterogeneous ZFC Sets (FiniteCivicSet{Any}) through full algebra
S_het_A = FiniteCivicSet{Any}([1, "alpha", :OR_1]; label="Mixed_A")
S_het_B = FiniteCivicSet{Any}(["alpha", :OR_2, 42]; label="Mixed_B")

het_union   = civic_union(S_het_A, S_het_B; ledger=ledger).value
het_inter   = civic_intersect(S_het_A, S_het_B; ledger=ledger).value
het_diff    = civic_setdiff(S_het_A, S_het_B; ledger=ledger).value
het_syms    = civic_filter(x -> x isa Symbol, het_union; label="x isa Symbol", ledger=ledger).value
het_strings = civic_image(string, S_het_A; ledger=ledger).value

println("  2. Explicit Heterogeneous ZFC Algebra (FiniteCivicSet{Any}):")
println("       Union (Mixed_A ∪ Mixed_B):          ", collect(het_union), " (", typeof(het_union), ")")
println("       Intersect (Mixed_A ∩ Mixed_B):      ", collect(het_inter))
println("       Difference (Mixed_A \\ Mixed_B):     ", collect(het_diff))
println("       Filtered Symbols (x isa Symbol):    ", collect(het_syms), " (", typeof(het_syms), ")")
println("       Image via `string` (auto-narrowed): ", collect(het_strings), " (", typeof(het_strings), ")")

# C. Finite & Infinite Heterogeneous Cartesian Products (T1 × T2 -> Tuple{T1, T2})
prod_fin = civic_product(FiniteCivicSet([1, 2]; label="IDs"), S_str_bit; ledger=ledger).value
println("  3. Finite Cross-Type Product (IDs × Bit_Tags):")
println("       Type:     ", typeof(prod_fin))
println("       Elements: ", sort(collect(prod_fin)))

prod_inf = civic_product(S_inf, S_str_pred; ledger=ledger).value
println("  4. Infinite Cross-Type Product (ℕ × StartsOrEndsWithA):")
println("       (42, \"alpha\") ∈ P: ", (42, "alpha") ∈ prod_inf)
println("       (42, \"beta\")  ∈ P: ", (42, "beta") ∈ prod_inf)
println("       (-5, \"alpha\") ∈ P: ", (-5, "alpha") ∈ prod_inf)

# D. Cross-Type Functional Maps: civic_image & civic_preimage (Int <-> String)
int_to_tag = x -> iseven(x) ? "even" : "odd"
img_str    = civic_image(int_to_tag, BitCivicSet(U_Int, [1, 2, 3, 4]; label="Bit_1to4"); ledger=ledger).value
pre_int    = civic_preimage(int_to_tag, S_bit, FiniteCivicSet(["odd"]; label="{odd}"); ledger=ledger).value

println("  5. Cross-Type Image & Pre-Image (Int <-> String):")
println("       image(iseven?\"even\":\"odd\", Bit_1to4)  = ", collect(img_str), " (", typeof(img_str), ")")
println("       preimage(iseven?\"even\":\"odd\", {odd}) = ", collect(pre_int), " (", typeof(pre_int), ")")

# E. Polymorphic FOL Quantification over Heterogeneous FiniteCivicSet{Any}
het_law = ForAllFormula(:x, :MixedSet, PredicateAtom(:non_empty_repr, VarTerm(:x)))
res_het_law = evaluate_with_ledger(
    het_law,
    (MixedSet = het_union, non_empty_repr = x -> !isempty(string(x)));
    ledger = ledger,
    note = "Verified polymorphic predicate across heterogeneous FiniteCivicSet{Any}"
    )
println("  6. Polymorphic FOL Proof over FiniteCivicSet{Any}:")
println("       ", res_het_law)

# ------------------------------------------------------------------------------
# 2B. CompositeCivicSet Stress Test (Zero-Copy Child-Pointer Set of Sets)
# ------------------------------------------------------------------------------
println("\n--- [PART 2B] COMPOSITE CIVIC SET (CHILD-POINTER SET OF SETS) ---")

comp_finite = CompositeCivicSet((S_bit, S_str_bit, S_het_A); label="MultiDomainBundle")
comp_nested = CompositeCivicSet((comp_finite, FiniteCivicSet([:TAG_X, :TAG_Y]; label="ExtraTags")); label="FlattenedScope")
comp_inf    = CompositeCivicSet((S_bit, S_inf); label="FinitePlusNat")

println("  1. Composite Display & Child Count:")
println("       comp_finite: ", comp_finite, " | IsFinite = ", IsFinite(typeof(comp_finite)))
println("       comp_nested: ", comp_nested, " (flattened to depth 1)")
println("       comp_inf:    ", comp_inf, " | IsFinite = ", IsFinite(typeof(comp_inf)), " | Cardinality = ", civic_cardinality(comp_inf))

# Deduplicated materialization & ZFC operations against CompositeCivicSet
comp_items   = collect(comp_finite)
comp_syms    = civic_filter(x -> x isa Symbol, comp_finite; label="x isa Symbol", ledger=ledger).value
comp_diff    = civic_setdiff(comp_finite, S_het_A; ledger=ledger).value

println("  2. Deduplication & ZFC Operations on CompositeCivicSet:")
println("       Deduplicated |MultiDomainBundle|: ", length(comp_items), " items -> ", comp_items)
println("       Filtered Symbols from Composite:  ", collect(comp_syms))
println("       Composite \\ Mixed_A (Remaining):  ", collect(comp_diff))

# FOL Universal Proof over CompositeCivicSet
comp_fol = ForAllFormula(:x, :Bundle, PredicateAtom(:is_defined, VarTerm(:x)))
res_comp_fol = evaluate_with_ledger(
    comp_fol,
    (Bundle = comp_finite, is_defined = x -> x !== nothing);
    ledger = ledger,
    note = "Verified universal invariant across child-pointer CompositeCivicSet"
    )
println("  3. FOL Proof over CompositeCivicSet:")
println("       ", res_comp_fol)

println("  4. Asymmetric Relations (Typed Set <-> CompositeCivicSet):")
println("       Bit_1to5 ⊆ MultiDomainBundle: ", civic_issubset(S_bit, comp_finite))
println("       Bit_1to5 ⊂ MultiDomainBundle: ", civic_ispropersubset(S_bit, comp_finite))

# ------------------------------------------------------------------------------
# 3. Inspect Ledger Summary, NDJSON Round-Trip & Causal Lineage Tree
# ------------------------------------------------------------------------------
t_step1_base = record!(ledger; source=:BoundaryGate, operation=:register_stress_base,
                       signage="U_Int ⊔ U_Str ⊔ U_Sym", note="Registered base domains for lineage audit")
t_comp_step2 = civic_intersect(comp_finite, S_bit; ledger=ledger, parents=[t_step1_base]).token_id
res_lineage  = evaluate_with_ledger(
    comp_fol,
    (Bundle = comp_finite, is_defined = x -> x !== nothing);
    ledger = ledger,
    parents = [t_comp_step2, res_comp_fol.token_id],
    note = "Verified composite FOL invariant with explicit multi-parent lineage"
)

replayed_stress = import_ndjson(export_ndjson(ledger))

println("\n--- [PART 3] LEDGER SUMMARY, NDJSON ROUND-TRIP & CAUSAL LINEAGE TREE ---")
println("  • Total Operations Audited:  ", length(ledger.ordered_ids))
println("  • DAG Integrity Verified:    ", verify_dag(ledger))
println("  • NDJSON Export -> Import:   ", length(replayed_stress.ordered_ids), " verified tokens")

println("\n  • Multi-Parent Causal Lineage Tree (Token #$(Int(res_lineage.token_id))):")
println(lineage_trail(ledger, res_lineage.token_id, 2))

println("\n  • Sample Heterogeneous Provenance Tokens (Last 4):")
for id in ledger.ordered_ids[end-3:end]
    show(stdout, MIME"text/plain"(), ledger.tokens[id])
    println("\n")
end


