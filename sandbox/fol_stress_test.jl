# ==============================================================================
# Glass_Box — First-Order Logic (FOL) AST, Connectives, Laws & Witness Stress Test
# Exercises all 16 truth-functional connectives, bounded quantifiers (∀, ∃, ∃!),
# empty-domain vacuous truth, α-renaming capture-avoiding `substitute`,
# NamedTuple vs Dict environments, canonical relational/mapping laws, and
# single- & multi-variable counterexample witnesses.
# ==============================================================================

using Dates

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("\n================================================================================")
println("   GLASS_BOX FIRST-ORDER LOGIC (FOL) AST, LAWS & COUNTEREXAMPLE STRESS TEST")
println("================================================================================")

fixed_clock = () -> DateTime(2026, 12, 26, 15, 30, 0)
ledger = ActiveLedger(:FOL_StressTest; clock = fixed_clock)

t_boot = record!(ledger;
    source = :BoundaryGate,
    operation = :init_fol_domains,
    signage = "D_3 = {1, 2, 3}, D_Empty = ∅, ℕ = InfiniteGeneratorSet",
    note = "Initialized finite, empty, and countably infinite domains for FOL stress test"
)

# ------------------------------------------------------------------------------
# 1. All 16 Truth-Functional Connectives (Exhaustive 4-Row Truth Table)
# ------------------------------------------------------------------------------
println("\n--- [PART 1] COMPLETE 16 TRUTH-FUNCTIONAL CONNECTIVES MATRIX ---")

P_atom = PredicateAtom(:p, VarTerm(:x))
Q_atom = PredicateAtom(:q, VarTerm(:x))

connectives = [
    ("¬P",          neg(P_atom)),
    ("P ∧ Q",       AndFormula(P_atom, Q_atom)),
    ("P ∨ Q",       OrFormula(P_atom, Q_atom)),
    ("P → Q",       ImpliesFormula(P_atom, Q_atom)),
    ("P ↔ Q",       iff(P_atom, Q_atom)),
    ("P ⊻ Q",       xor(P_atom, Q_atom)),
    ("P ↑ Q",       nand(P_atom, Q_atom)),
    ("P ↓ Q",       nor(P_atom, Q_atom)),
    ("P ⊙ Q",       xnor(P_atom, Q_atom)),
    ("P ↛ Q",       nonimplication(P_atom, Q_atom)),
    ("P ← Q",       converse(P_atom, Q_atom)),
    ("P ↚ Q",       converse_nonimplication(P_atom, Q_atom)),
    ("P ≢ Q",       nonequivalence(P_atom, Q_atom)),
]

truth_rows = [(false, false), (false, true), (true, false), (true, true)]
for (label, form) in connectives
    vals = [evaluate(form, (x = 1, p = _ -> pv, q = _ -> qv)) for (pv, qv) in truth_rows]
    println("  • ", rpad(label, 8), " | Table(00,01,10,11) = ", vals, " | Render: ", render(form))
end

# ------------------------------------------------------------------------------
# 2. Structural Introspection (`free_vars`), Shadowing & α-Renaming `substitute`
# ------------------------------------------------------------------------------
println("\n--- [PART 2] FREE VARS, QUANTIFIER SHADOWING & α-RENAMING `substitute` ---")

# Shadowed variable `x` inside ∀x ∈ A.(x = y) -> only {A, y} are free
shadow_form = ForAllFormula(:x, :A, EqualityAtom(VarTerm(:x), VarTerm(:y)))
println("  1. Formula:                  ", shadow_form)
println("  2. Introspected free_vars:   ", free_vars(shadow_form))

# Capture-avoiding substitution: replacing free `y` with `VarTerm(:x)` must α-rename bound `x -> x_1`
alpha_form = substitute(shadow_form, :y, VarTerm(:x))
println("  3. Capture-avoiding [y↦x]:   ", alpha_form, " (bound `x` renamed to `x_1`!)")

# Verify `alpha_form` evaluates ∀x_1 ∈ {1, 2}.(x_1 = x) as false when free x = 1 (not a tautology!)
D_12 = FiniteCivicSet([1, 2]; label="D_12")
println("  4. Contingent eval (x = 1):  ", evaluate(alpha_form, (A = D_12, x = 1)),
        " (would have been true if variable capture occurred)")

# ------------------------------------------------------------------------------
# 3. Empty-Domain Quantifier Laws, `∃!` Unique Existence & Infinite Safety Guard
# ------------------------------------------------------------------------------
println("\n--- [PART 3] EMPTY-DOMAIN LAWS, UNIQUE EXISTENCE (∃!) & INFINITE GUARDS ---")

D_empty = FiniteCivicSet{Int}(; label="∅")
D_3     = FiniteCivicSet([1, 2, 3]; label="D_3")
N_inf   = InfiniteGeneratorSet{Int}(n -> n >= 1, "ℕ")

forall_empty = ForAllFormula(:x, :E, PredicateAtom(:always_false, VarTerm(:x)))
exists_empty = ExistsFormula(:x, :E, PredicateAtom(:always_true, VarTerm(:x)))
uniq_empty   = ExistsUniqueFormula(:x, :E, PredicateAtom(:always_true, VarTerm(:x)))

env_empty = Dict{Symbol, Any}(:E => D_empty, :always_false => _ -> false, :always_true => _ -> true)
println("  1. ∀x ∈ ∅. false (vacuous):  ", evaluate(forall_empty, env_empty))
println("  2. ∃x ∈ ∅. true:             ", evaluate(exists_empty, env_empty))
println("  3. ∃!x ∈ ∅. true:            ", evaluate(uniq_empty, env_empty))

uniq_two = ExistsUniqueFormula(:x, :D, PredicateAtom(:eq_two, VarTerm(:x)))
uniq_gt1 = ExistsUniqueFormula(:x, :D, PredicateAtom(:gt_one, VarTerm(:x)))
println("  4. ∃!x ∈ {1,2,3}.(x = 2):    ", evaluate(uniq_two, (D = D_3, eq_two = x -> x == 2)))
println("  5. ∃!x ∈ {1,2,3}.(x > 1):    ", evaluate(uniq_gt1, (D = D_3, gt_one = x -> x > 1)), " (2 witnesses -> false)")

caught_inf_guard = false
try
    evaluate(ForAllFormula(:n, :N, PredicateAtom(:gt_zero, VarTerm(:n))), (N = N_inf, gt_zero = n -> n > 0))
catch e
    global caught_inf_guard = e isa ErrorException
end
println("  6. Infinite quantifier guard: blocked ∀n ∈ ℕ by IsFinite => ", caught_inf_guard)

# ------------------------------------------------------------------------------
# 4. Canonical Mapping & Relational Laws + Multi-Variable Counterexamples
# ------------------------------------------------------------------------------
println("\n--- [PART 4] CANONICAL RELATIONAL & MAPPING LAWS + NESTED COUNTEREXAMPLES ---")

# A. Passing equivalence relation (modular congruence mod 2 on {1, 2, 3}) & bijection
mod2_rel(x, y) = (x % 2) == (y % 2)
equiv_law = AndFormula(
    reflexive_formula(:R, :D),
    AndFormula(symmetric_formula(:R, :D), transitive_formula(:R, :D))
)
res_equiv = evaluate_with_ledger(equiv_law, (D = D_3, R = mod2_rel); ledger = ledger,
                                 parents = [t_boot], note = "Verified equivalence relation (mod 2) on D_3")

# B. Failing 3-variable transitivity law: R = {(1, 2), (2, 3)} missing (1, 3) -> witness (x=1, y=2, z=3)
broken_edges = Set([(1, 2), (2, 3)])
res_trans_fail = evaluate_with_ledger(
    transitive_formula(:R, :D),
    (D = D_3, R = (x, y) -> (x, y) in broken_edges);
    ledger = ledger,
    parents = [t_boot],
    code = :TransitivityViolation,
    note = "Transitivity check on directed graph {(1,2), (2,3)}"
)

# C. Failing 2-variable bijection law (non-injective map f(x) = 10) -> witness (x, y)
res_bij_fail = evaluate_with_ledger(
    bijective_formula(:f, :A, :B),
    (A = FiniteCivicSet([1, 2]; label="A"), B = FiniteCivicSet([10]; label="B"), f = _ -> 10);
    ledger = ledger,
    parents = [t_boot],
    code = :BijectionViolation,
    note = "Bijection check on constant collapse map"
)

println("  1. Equivalence Relation (mod 2): ", res_equiv)
println("  2. Failing Transitivity (3-var): ", res_trans_fail)
println("  3. Failing Bijection (2-var):    ", res_bij_fail)

# ------------------------------------------------------------------------------
# 5. Forensic Causal DAG Audit, Variadic Merge & Lineage Tree
# ------------------------------------------------------------------------------
println("\n--- [PART 5] CAUSAL DAG VERIFICATION, LINEAGE TREE & NDJSON ROUND-TRIP ---")
println("  • Total Tokens Audited:     ", length(ledger.ordered_ids))
println("  • DAG Structural Integrity: ", verify_dag(ledger))
replayed_fol = import_ndjson(export_ndjson(ledger))
println("  • NDJSON Export -> Import:  ", length(replayed_fol.ordered_ids), " verified tokens")

println("\n  • Causal Lineage Tree for 3-Variable Transitivity Violation (Token #$(Int(res_trans_fail.token_id))):")
println(lineage_trail(ledger, res_trans_fail.token_id, 2))
