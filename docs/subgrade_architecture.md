# Phase 1: Subgrade Architecture (`Symbolic Domain Kernel`)

*Glass_Box* models operational domains as explicit mathematical structures—sets, external attribute maps, two-valued first-order logic, and an append-only causal ledger—rather than mutable records and scattered procedural checks. Although implemented in Julia, the abstractions map directly to any strongly typed language (F#, Rust, Lean).

![Symbolic Domain Kernel & Executable Domain Algebras](diagrams/kernel_architecture.png)

---

## Module Layout & Core Invariants (`src/subgrade/`)

| File | Responsibility |
| :--- | :--- |
| `src/GlassBox.jl` | Top-level module exports and includes |
| `src/subgrade/Provenance.jl` | Causal DAG ledger (`ActiveLedger` / `NullLedger`), `NDJSON` I/O, and `CivicResult` railroad |
| `src/subgrade/CivicSet.jl` | `AbstractCivicSet{T}`, Holy Traits, `5` set representations, and ZFC combinators |
| `src/subgrade/CivicFiber.jl` | `AbstractCivicFiber{B, V}`, `6` fiber representations, domain checks, and combinators |
| `src/subgrade/FOL.jl` | Two-valued `FOL` AST, quantifiers (`∀`, `∃`, `∃!`), α-renaming `substitute`, and counterexamples |

### Core Subgrade Rules
1. **Immutable Base Identifiers & Defensive Input Copying:** Domain elements ($u \in U$) are lightweight immutable values (`Symbol`, `Int`, etc.). Public constructors copy caller-owned `Set`, `Vector`, and `Dict` inputs so later caller mutations cannot corrupt hashes or index maps. Internal `_unchecked_*` constructors share private carrier structures without extra allocation.
2. **Orthogonal Composition:** Sets, external fibers, logical rules, and provenance tokens compose without inheritance hierarchies.
3. **Dual-Purpose `FOL` AST:** Formulas exist as immutable data structures that render notation (`render`), report required environment symbols (`free_vars`), and execute short-circuiting checks (`evaluate`).
4. **Operation-Boundary Provenance:** Every algebraic operation emits one `ProvenanceToken` with its formula/set signage, parent IDs, and UTC timestamp (`ActiveLedger`), while speculative solver loops opt into `NullLedger()` (`0` bytes allocated).

---

## Set Theory (`AbstractCivicSet{T}`)

`AbstractCivicSet{T}` does not subtype `Base.AbstractSet{T}` so infinite and rule-defined sets cannot trigger accidental enumeration loops. All finite representations implement extensional `Base.==` (`civic_equal`) and consistent `Base.hash` regardless of representation or carrier ordering.

![Julia Set Architecture: AbstractCivicSet{T}](diagrams/civic_set_structure.png)

### Representations & Scaling Bounds

| Type | Backing Storage | Practical Bound | Use Case |
| :--- | :--- | :--- | :--- |
| `FiniteCivicSet{T}` | Copied `Set{T}` + `label` | `0 to ~250` items | Small local sets (`FiniteCivicSet{Any}` for flat mixed-type ZFC sets) |
| `BitCivicSet{T}` | Validated carrier `U` + `BitSet` | `~250 to 10M+` items | Large epoch-indexed universes ($U_R, U_G, U_S$) with `< 5 μs` bitwise ops |
| `PredicateSet{T, F}` | Characteristic function $P(x)$ | `0 to ∞` (`0` bytes) | Lazy filters and symbolic complements |
| `InfiniteGeneratorSet{T, G}` | Generator predicate $G(x)$ | Countable $\aleph_0$ (`0` bytes) | Unbounded discrete timelines and ID sequences |
| `CompositeCivicSet{C}` | Flattened `Tuple` of child sets | `2 to ~24` child sets | Zero-copy multi-universe scopes ($U_R \cup U_S \cup U_L$) |

### Traits & Decidability
* `IsFinite` separates **guaranteed enumerable-finite (`FiniteTrait`)** from **symbolic / non-enumerable (`InfiniteTrait`)** (since finiteness of arbitrary predicates is undecidable by Rice's theorem).
* `IsCountable` separates `CountableTrait` from `UncountableTrait`.
* Binary operations dispatch on `(IsFinite(A), IsFinite(B))`: `FiniteTrait ∩ InfiniteTrait` materializes a concrete finite set; `InfiniteTrait ∩ InfiniteTrait` returns a lazy `PredicateSet`.
* `civic_powerset` enforces both a caller `max_elements` cap (`Violation(:PowersetExplosionGuard)`) and a hard `MAX_POWERSET_BITS = Sys.WORD_SIZE - 2` (`62`) ceiling to prevent `1 << n` integer overflow.

### Upstream Contracts (`Phase 2–4`)
* **Keep Base Universes Few (`~5–10`) & Wide:** Put thousands/millions of homogeneous entities in a single `BitCivicSet{T}` and reserve `CompositeCivicSet` for joining distinct universes (`2 to ~24` children). When Phase 2 needs hundreds of dynamic blocks, use `Vector`- or `Dict`-backed `PartitionSet` / `SheafCover` types instead of wide tuples.
* **Narrow Before Enumerating:** `x ∈ comp` and `civic_intersect(comp, U_Typed) -> BitCivicSet{T}` run without boxing, whereas `length(comp)` and `collect(comp)` materialize a `Set{Any}` in $O(N)$ time to deduplicate overlaps.
* **Avoid Hashing Massive Sets Directly:** Wrap multi-million-element `BitCivicSet`s in lightweight epoch-ID handles if using them as `Dict` keys in Phase 3/4 solvers.

## Two-Valued First-Order Logic (`AbstractFormula{S}`)

`FOL.jl` implements strict two-valued logic (`true` / `false`, no three-valued `NULL`) over `NamedTuple` (`0`-allocation) or `AbstractDict{Symbol}` environments using stack-chained `ScopedEnv` frames:

![Dual-Purpose First-Order Logic AST: AbstractFormula{S}](diagrams/fol_signage_architecture.png)

* **Rendering & Introspection:** `render(φ)` outputs canonical notation (`∀r ∈ Booked.(σ(r) = Ready)`); `free_vars(φ)` returns unbound environment dependencies; `validate_env(φ, env)` checks missing bindings before evaluation; `substitute` performs capture-avoiding replacement with automatic α-renaming (`x -> x_1`) when a replacement term contains a bound variable.
* **Connectives & Quantifiers:** Supports all 16 truth-functional connectives, bounded quantifiers (`∀`, `∃`, single-pass `∃!`), empty-domain laws ($\forall x \in \emptyset \equiv \text{true}$, $\exists x \in \emptyset \equiv \text{false}$, $\exists! x \in \emptyset \equiv \text{false}$), and `IsFinite` guards against quantifying over infinite sets.
* **Counterexamples (`find_counterexample`):** Recursively traverses failing nested `ForAllFormula` and `AndFormula` nodes to report the first minimal violating witness (e.g., `x = CASE_101, y = CASE_104` on double-booked suites).
* **Canonical Law Builders:** `subset_formula`, `disjoint_formula`, `domain_restriction_formula`, `closure_formula`, `set_equality_formula`, `injective_formula`, `surjective_formula`, `bijective_formula`, `reflexive_formula`, `symmetric_formula`, `antisymmetric_formula`, `transitive_formula`, `involution_formula`.
* **Upstream Contract (`Phase 2–4`):** Keep formula nesting depth under `~15–20` levels so `ScopedEnv` types stay compact; break deeper rule chains into staged `ActiveLedger` lemmas.

---

## External Civic Fibers (`AbstractCivicFiber{B, V}`)

A `CivicFiber` ($\pi : E \to B$) maps base elements $b \in B$ to external attributes $v \in V$ via `fiber_at(F, b)` / `F(b)`:

![Civic Fiber Architecture: AbstractCivicFiber{B, V}](diagrams/civic_fiber_structure.png)

| Type | Storage Layout | Practical Bound | Use Case |
| :--- | :--- | :--- | :--- |
| `ConstantFiber{B, V}` | Single scalar `val::V` | Uniform ($\forall b \in B$) | Property-wide defaults; `set_fiber` auto-promotes to `DictFiber` or `IndexedFiber` |
| `IndexedFiber{B, V}` | Copied `U` + `Vector{V}` | `~250 to 10M+` items | Dense carrier-aligned attributes (`< 1 μs` lookup) |
| `DictFiber{B, V}` | Copied `Dict{B, V}` + fallback | `0 to ~250` overrides | Sparse overrides and open dynamic entities |
| `DerivedFiber{B, V, Fn}` | Pure function `fn::Fn` | Computed (`0` bytes) | Calculated values and composed projections ($g \circ F$) |
| `PiecewiseFiber{B, V, Fs}` | Flattened `Tuple` of child fibers | `2 to ~24` child fibers | Multi-universe coproduct routing over `CompositeCivicSet` |
| `RestrictedFiber{B, V, F, S}` | Child fiber `F` + `AbstractCivicSet` `S` | Domain-scoped ($\pi\vert_S$) | Domain-bounded projections and layered overrides |

### Upstream Fiber Contracts (`Phase 2–4`)
* **Safe Domain Checks:** `has_fiber_key(F, b)` checks membership in $O(1)$ without exceptions, so `where_fiber(F, pred)` returns `false` on out-of-domain keys.
* **Mutations:** `set_fiber` is defined only on state-bearing fibers (`ConstantFiber`, `IndexedFiber`, `DictFiber`, `PiecewiseFiber`), never on `DerivedFiber` or `RestrictedFiber`.
* **Precedence in `PiecewiseFiber`:** Because `DerivedFiber{B, V}` has no stored key set (`has_fiber_key == true` for all `b::B`), wrap it with `restrict_fiber` before placing it ahead of other children in a `PiecewiseFiber`.

---

## Provenance Ledger & Three-Track Railroad (`AbstractLedger`)

![Operation-Level Provenance & Three-Track Railroad Architecture](diagrams/provenance_ledger_architecture.png)

* **`ProvenanceToken`:** Immutable record with `id::UInt64`, `epoch_id::Symbol`, `timestamp::DateTime`, `source::Symbol`, `operation::Symbol`, `status::Symbol` (`:Valid`, `:Warning`, `:Violation`), `step::Int` (`1 + max(parent.step)`), defensively copied `parents::Vector{UInt64}`, `signage::String`, and `note::String`.
* **DAG Verification & `NDJSON`:** `verify_dag` checks monotonic IDs, acyclic parent edges (`pid < tok.id`), step depth, and chronological ordering (`tok.timestamp >= parent.timestamp` when `check_timestamps=true`). `export_ndjson` and `import_ndjson` serialize and replay ledgers with full DAG verification; `lineage_trail(ledger, id; max_depth=32)` renders ancestor load paths.
* **Three-Track Railroad:** `CivicResult{T} = Union{Valid{T}, Warning{T}, Violation}` chains sequentially via `and_then` and merges parallel branches via `combine_results` (binary and variadic `3+` overloads), accumulating warnings while halting on the first `Violation`.
* **Upstream Replay Contract (`Phase 2–4`):** Only `Step == 1` (`BoundaryGate`) tokens introduce external inputs; derived tokens (`Step ≥ 2`) store compact signage and parent pointers. Attach structured intake payloads to `Step 1` events so historical `NDJSON` streams can be deterministically re-executed and checked against recorded `Step ≥ 2` tokens.

---

## Verification & Showcases

* **Test Suite (`test/runtests.jl` + `test/subgrade_tests.jl`):** `208 / 208` passing tests covering all four modules, trait guards, `MAX_POWERSET_BITS`, extensional `==`/`hash`, defensive container copies, `PiecewiseFiber`/`RestrictedFiber` scoping, α-renaming `substitute`, multi-variable counterexamples, timestamp verification, `import_ndjson`, and variadic `combine_results`.
* **Showcases (`sandbox/`):**
  * `sandbox/set_combinatorics_stress.jl` — `5 × 5` (`100`-path) set trait matrix, `Int × String` products, `FiniteCivicSet{Any}`, `CompositeCivicSet`, `NDJSON` round-trip, and `lineage_trail`.
  * `sandbox/fiber_stress_test.jl` — All `6` fiber types, copy-on-write promotion, `where_fiber` pullbacks, `PiecewiseFiber` over `CompositeCivicSet`, 3-way `combine_results`, and `lineage_trail`.
  * `sandbox/fol_stress_test.jl` — All `16` truth-functional connectives, empty-domain quantifier laws, α-renaming capture-avoiding `substitute`, and nested multi-variable counterexamples.  
  * `sandbox/nut_packaging_demo.jl` — Nut sorting, exact `Rational{Int}` margins, `CompositeCivicSet` scope, 3-way `combine_results`, reserve warnings, moisture `Violation`, and `NDJSON` replay.
  * `sandbox/medical_surgical_showcase.jl` — Surgical suite sterilization fibers, `WingTelemetry` (`PiecewiseFiber` + `RestrictedFiber`), `bijective_formula`, `∃!`, single- and multi-variable counterexamples, and 8-step `lineage_trail`.
