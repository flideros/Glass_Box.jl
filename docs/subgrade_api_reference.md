# Phase 1: Subgrade API Reference (`src/subgrade/`)

Quick-reference index of all exported types and functions across `Provenance.jl`, `CivicSet.jl`, `CivicFiber.jl`, and `FOL.jl`.

---

## `Provenance.jl` — Causal DAG & Three-Track Railroad

### Types & Ledgers
* `ProvenanceToken` — Immutable 4-cluster audit record (`id`, `epoch_id`, `timestamp`, `source`, `operation`, `status`, `step`, `parents`, `signage`, `note`).
* `AbstractLedger` — Root supertype for provenance sinks.
* `ActiveLedger(epoch_id=:DefaultEpoch; clock=..., io=nothing)` — Default in-memory causal DAG with optional streaming `NDJSON` `IO` sink.
* `NullLedger()` — Zero-allocation no-op ledger for speculative solver sweeps.
* `Valid{T}(value, token_id)` — Successful `CivicResult{T}` track.
* `Warning{T}(value, warnings, message, token_id)` — Committed `CivicResult{T}` track carrying soft threshold warnings.
* `Violation(code, message, signage, token_id)` — Halting `CivicResult{T}` track for failed hard invariants.
* `CivicResult{T}` — Union coproduct `Union{Valid{T}, Warning{T}, Violation}`.

### Recording, DAG Inspection & Railroad Combinators
* `record!(ledger; source, operation, status=:Valid, parents=UInt64[], signage="", note="") -> UInt64` — Appends a token (returns `0` on `NullLedger`).
* `describe(p::ProvenanceToken) -> String` — Formats a single-line human summary of a token.
* `root_sources(ledger, token_id) -> Vector{ProvenanceToken}` — Walks the DAG backward to extract all `Step == 1` origin tokens.
* `lineage_trail(ledger, token_id, indent=0; max_depth=32) -> String` — Renders an indented causal ancestry tree.
* `tokens_by_status(ledger, status) -> Vector{ProvenanceToken}` — Filters tokens by `:Valid`, `:Warning`, or `:Violation`.
* `verify_dag(ledger; check_timestamps=true) -> Bool` — Validates acyclic parentage, step depth, `ordered_ids`, and UTC timestamp monotonicity.
* `export_ndjson(ledger) -> String` / `import_ndjson(raw; verify=true) -> ActiveLedger` — Lossless `NDJSON` serialization and verified replay.
* `print_ledger([io], ledger)` — Pretty-prints all tokens in `MIME"text/plain"` format.
* `and_then(f, res::CivicResult) -> CivicResult` — Monadic sequential pipeline propagating warnings and short-circuiting on `Violation`.
* `combine_results(f, r1, r2, [r3, ...]) -> CivicResult` — Merges 2+ parallel branches, accumulating warnings and parent IDs.

---

## `CivicSet.jl` — ZFC Set Algebra & Holy Traits

### Traits & Set Representations
* `AbstractCivicSet{T}` — Root supertype (`x ∈ S` membership contract; decoupled from `Base.AbstractSet{T}`).
* `IsFinite(::Type)` -> `FiniteTrait()` | `InfiniteTrait()` — Compile-time enumerability trait.
* `IsCountable(::Type)` -> `CountableTrait()` | `UncountableTrait()` — Compile-time cardinality class trait.
* `FiniteCivicSet{T}(itr; label="")` — Defensively copied hash-backed set (`0 to ~250` items; `{Any}` for mixed ZFC sets).
* `BitCivicSet(universe, initial_elements=T[]; label="")` — Carrier-aligned `BitSet` (`~250 to 10M+` items) with validated `index_map`.
* `PredicateSet{T}(pred, label="P(x)")` — Lazy intensional filter `{x | P(x)}` (`0` bytes storage).
* `InfiniteGeneratorSet{T}(pred, label="G")` — Countably infinite rule-defined domain ($\aleph_0$, `0` bytes storage).
* `CompositeCivicSet(children; label="")` — Zero-copy flattened `Tuple` of `2 to ~24` child sets across distinct universes.

### Relations & Algebraic Combinators
* `civic_isempty(A) -> Bool` / `civic_cardinality(A) -> Union{Int, Symbol}` — Emptiness and size (`Int`, `:CountablyInfinite`, `:Uncountable`).
* `civic_issubset(A, B)` / `civic_ispropersubset(A, B)` / `civic_isdisjoint(A, B)` / `civic_equal(A, B)` — Set relations (`==` and `hash` delegate to `civic_equal` on finite sets).
* `civic_complement(A, [U]; ledger, parents) -> Valid` — Symbolic complement (`PredicateSet`), mask inversion (`BitCivicSet`), or relative `U \ A`.
* `civic_intersect(A, B; ledger, parents)` / `civic_union` / `civic_setdiff` / `civic_symdiff` — Trait-dispatched `∩`, `∪`, `\`, and `△`.
* `civic_product(A, B; ledger, parents) -> Valid` — Cartesian product $A \times B$ (`FiniteCivicSet{Tuple}` or lazy `PredicateSet{Tuple}`).
* `civic_powerset(A; max_elements=16, ledger, parents) -> CivicResult` — Power set $\mathcal{P}(A)$ with policy cap and `MAX_POWERSET_BITS` (`62`) guard.
* `civic_image(f, A; codomain=nothing, ledger, parents)` / `civic_preimage(f, domain, codomain_subset; ledger, parents)` — Direct image $f(A)$ and pre-image $f^{-1}(B)$.
* `civic_filter(pred, A; label="P(x)", ledger, parents) -> Valid` — ZFC comprehension $\{x \in A \mid P(x)\}$.

---

## `CivicFiber.jl` — External Attribute Projections

### Fiber Representations & Introspection
* `AbstractCivicFiber{B, V}` — Root projection contract (`fiber_at(F, b)` and callable `F(b)`).
* `ConstantFiber{B, V}(val; label="")` — Uniform scalar projection $\forall b \in B \mapsto \text{val}$.
* `IndexedFiber(universe, values; label="")` — Dense carrier-aligned `Vector{V}` projection (`< 1 μs` lookup).
* `DictFiber(map, [default]; label="")` — Sparse `Dict{B, V}` projection with optional fallback default.
* `DerivedFiber{B, V}(fn; label="")` — Computed functional projection `fn(b)` (`0` bytes storage).
* `PiecewiseFiber(fibers; label="")` — Multi-universe coproduct `Tuple` of child fibers routed via `has_fiber_key`.
* `RestrictedFiber(fiber, domain, label="")` — Domain-scoped projection $\pi\vert_S$ preserving exact `has_fiber_key` boundaries.
* `has_fiber_key(F, b) -> Bool` / `fiber_at(F, b) -> V` — Safe $O(1)$ domain key check and attribute lookup.

### Transitions & Algebraic Combinators
* `set_fiber(F, b, new_val; [universe], ledger, parents, note="") -> Valid` — Copy-on-write state update (auto-promotes `ConstantFiber`).
* `promote_indexed(F::ConstantFiber, universe, b, new_val; ledger, parents) -> Valid` — Promotes uniform fiber to `IndexedFiber`.
* `where_fiber(F, pred; label="") -> PredicateSet{B}` — Domain-guarded pullback $\{b \in \text{dom}(F) \mid \text{pred}(F(b))\}$.
* `compose_fibers(g, F, W=Any; label="") -> DerivedFiber` — Functional composition $g \circ F$.
* `pair_fibers(F1, F2; label="") -> DerivedFiber` — Product bundle $\langle F_1, F_2 \rangle : B \to V_1 \times V_2$.
* `restrict_fiber(F, domain_subset; label="") -> RestrictedFiber` — Restricts fiber domain to `domain_subset`.

---

## `FOL.jl` — Two-Valued First-Order Logic AST

### Terms, Formulas & Scoping
* `AbstractTerm{S}`: `VarTerm(sym)`, `ConstTerm(sym)`, `FuncTerm(fn, args...)`
* `AbstractFormula{S}`: `PredicateAtom(pred, args...)`, `EqualityAtom(lhs, rhs)`, `NotFormula(body)`, `AndFormula(lhs, rhs)`, `OrFormula(lhs, rhs)`, `ImpliesFormula(lhs, rhs)`, `ForAllFormula(var, domain, body)`, `ExistsFormula(var, domain, body)`, `ExistsUniqueFormula(var, domain, body)`
* `ScopedEnv(parent, key, val)` — Stack-chained lexical binding frame for quantifier evaluation.

### Connectives & Canonical Law Builders
* `neg`, `iff`, `Base.xor`, `Base.nand`, `Base.nor`, `xnor`, `nonimplication`, `converse`, `converse_nonimplication`, `nonequivalence` — Complete 16 truth-functional connectives.
* `member_of(t, set_term)` / `subset_formula(A, B)` / `disjoint_formula(A, B)` / `set_equality_formula(A, B)` — Set-theoretic formula builders.
* `domain_restriction_formula(f, A, B)` / `closure_formula(f, A)` / `injective_formula(f, A)` / `surjective_formula(f, A, B)` / `bijective_formula(f, A, B)` / `involution_formula(f, A)` — Mapping laws.
* `reflexive_formula(R, A)` / `symmetric_formula(R, A)` / `antisymmetric_formula(R, A)` / `transitive_formula(R, A)` — Binary relation laws.

### Rendering, Introspection & Proof Execution
* `render(ast) -> String` — Renders canonical mathematical notation (`∀`, `∃`, `∃!`, `∧`, `∨`, `→`, `¬`, `∈`).
* `free_vars(φ) -> Set{Symbol}` / `validate_env(φ, env) -> Bool` — Extracts unbound environment symbols and validates `NamedTuple` or `AbstractDict{Symbol}` bindings.
* `substitute(ast, var, rep)` — Capture-avoiding substitution with automatic α-renaming (`x -> x_1`).
* `evaluate(φ, env) -> Bool` — Trait-guarded two-valued evaluator (`IsFinite` checked on all quantifiers).
* `find_counterexample(φ, env) -> Union{String, Nothing}` — Extracts the first minimal single- or multi-variable witness for failing `∀` / `∧` formulas.
* `evaluate_with_ledger(φ, env; ledger, parents, code=:FOLInvariantViolation, note="") -> CivicResult{Bool}` — Executes proof and records `Valid` or `Violation` (with counterexample) in the ledger.
