# Subgrade Stress Benchmarks: Set Trait Matrix, Multi-Universe Fibers & FOL AST

**Source Scripts:**
* `sandbox/set_combinatorics_stress.jl`
* `sandbox/fiber_stress_test.jl`
* `sandbox/fol_stress_test.jl`

**Verification:** `208 / 208` unit, boundary, and adversarial tests passing (`test/runtests.jl`)

---

## `5 × 5` Pairwise Set Trait Matrix (`100` Operator Paths)

`sandbox/set_combinatorics_stress.jl` exercises all **25 ordered pairs** across the 5 `AbstractCivicSet` representations (`FiniteCivicSet`, `BitCivicSet`, `PredicateSet`, `InfiniteGeneratorSet`, `CompositeCivicSet`) over all 4 binary ZFC operators (`∪`, `∩`, `\`, `△`):

* **Compile-Time Trait Routing:**
  * `BitCivicSet op BitCivicSet` executes on hardware `BitSet` paths (`0` element boxing).
  * `FiniteTrait ∩ InfiniteTrait` (e.g., `Bit_1to5 ∩ MultOf3` or `Bit_1to5 ∩ ℕ`) materializes a concrete `BitCivicSet` or `FiniteCivicSet`.
  * `InfiniteTrait op InfiniteTrait` composes lazy `PredicateSet` closures with `0` bytes allocated.
* **Cross-Type & Composite Narrowing:**
  * Blocks accidental `Int ∪ String` at dispatch (`MethodError`), while supporting explicit `FiniteCivicSet{Any}` sets and cross-type `Int × String` products.
  * `CompositeCivicSet` flattens nested composites to depth 1, deduplicates overlapping elements in $O(N)$, and narrows back into typed `BitCivicSet{Int64}` upon intersection (`MultiDomainBundle ∩ Bit_1to5`).

---

## Multi-Universe `CivicFiber` & `PiecewiseFiber` Stress Test

`sandbox/fiber_stress_test.jl` verifies all **6 fiber representations** under copy-on-write state transitions and multi-universe `FOL` proofs:

* **Auto-Promotion & Snapshot Isolation:** Calling `set_fiber` on `ConstantFiber(:Standby)` without `universe` promotes to sparse `DictFiber`; passing `universe=U_Sym` promotes to dense `IndexedFiber` while keeping prior fiber snapshots immutable.
* **Domain Introspection (`has_fiber_key`):** Prevents `KeyError` / `DomainError` when `where_fiber` or `RestrictedFiber` probes out-of-domain keys (`:GHOST_UNIT`).
* **Coproduct `PiecewiseFiber` + `CompositeCivicSet`:** Routes `Int`, `String`, and `Symbol` lookups through a single `PiecewiseFiber((effective_load, partial_dict, f_dense))` scoped by `CompositeCivicSet`, verified by `FOL` universal quantification (`Valid(true | Token #6)`) and merged via 3-way variadic `combine_results` (`Token #7`).

---

## First-Order Logic (`FOL`) Connectives, Substitution & Counterexample Stress Test

`sandbox/fol_stress_test.jl` verifies all symbolic, introspective, and proof-execution paths of `FOL.jl`:

* **Truth-Functional Completeness:** Evaluates the 4-row truth table across all 16 truth-functional connectives (`¬`, `∧`, `∨`, `→`, `↔`, `⊻`, `↑`, `↓`, `⊙`, `↛`, `←`, `↚`, `≢`, plus tautology/contradiction).
* **Shadowing & Capture-Avoiding α-Renaming (`substitute`):** Strips shadowed quantifier variables in `free_vars` (`∀x ∈ A.(x = y) -> Set([:A, :y])`) and α-renames bound variables (`∀x_1 ∈ A.(x_1 = x)`) when substituting `[y ↦ x]`.
* **Empty-Domain Quantifiers & `InfiniteTrait` Guards:** Verifies vacuous truth ($\forall x \in \emptyset \equiv \text{true}$, $\exists x \in \emptyset \equiv \text{false}$, $\exists! x \in \emptyset \equiv \text{false}$) over `Dict{Symbol, Any}` environments and blocks unbounded quantification over `InfiniteGeneratorSet` (`ℕ`).
* **Multi-Variable Counterexample Extraction (`find_counterexample`):** Extracts the exact 3-variable witness (`x = 1, y = 2, z = 3`) when transitivity fails on directed graph `{(1,2), (2,3)}`, and the 2-variable witness (`x = 2, y = 1`) when injectivity fails on a constant map.
