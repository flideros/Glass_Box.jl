# Glass_Box.jl

*Glass_Box.jl* is a symbolic domain kernel written in Julia built on the premise that operational systems should be constructed directly as **executable mathematical structures**—not assembled from mutable database rows, scattered validation checks, and bolted-on audit logs.

It starts with a basic foundation of sets (`CivicSet`), external attributes (`CivicFiber`), two-valued first-order logic (`FOL`), and a causal provenance ledger. On top of that foundation, you can build law-checked algebras, intervals, and domain models where rules are enforced by structure rather than after-the-fact checks. Every state transition must pass its logical invariants before committing, logging an immutable `ProvenanceToken` with the formula checked, its parent history, and the exact counterexample if something fails.

The codebase is built in layers, like civil site work from the ground up. After locking down the **Subgrade** (sets, fibers, logic, and provenance), the project moves through **Structural Fill** (intervals, multisets, quotients, abstract algebras, and categories), **Reinforcement** (abstract syntax trees and deterministic `cata` folds for reports and provenance polynomials), and **Domain Algebras** (complete, executable models grounded in formal literature, starting with a hospitality/inn specification), before connecting external system boundaries and automated chaos-testing harnesses.

![Symbolic Domain Kernel & Executable Domain Algebras](docs/diagrams/kernel_architecture.png)

---

## Current Milestone: `Phase 2 — Structural Fill (In Progress)` (`375 / 375` Passing Tests)

`Phase 1: Subgrade` (`208 / 208` tests) is complete and frozen at `v0.1.0`. `Phase 2: Structural Fill` (`167 / 167` tests so far) is actively layering law-checked mathematical structures directly on top of the Subgrade.

### Core Modules (`src/subgrade/`)

| Module            | Role |
| :--- | :---------------- |
| **`Provenance.jl`** | Append-only causal DAG (`ActiveLedger`), zero-allocation speculative mode (`NullLedger`), UTC chronology verification (`verify_dag`), `NDJSON` round-trip replay (`export_ndjson` / `import_ndjson`), and the Three-Track Railroad (`Valid`, `Warning`, `Violation`). **Zero internal dependencies** (uses only `Dates` and `JSON`) and can be dropped directly into any Julia codebase. |
| **`CivicSet.jl`**   | Decoupled ZFC set algebra (`AbstractCivicSet{T}`) with compile-time Holy Traits (`IsFinite`, `IsCountable`), unified extensional equality (`==` / `hash`), and 5 representations: `FiniteCivicSet`, `BitCivicSet`, `PredicateSet`, `InfiniteGeneratorSet`, and zero-copy `CompositeCivicSet`. |
| **`CivicFiber.jl`** | External attribute projections (`AbstractCivicFiber{B, V}`) keeping base elements immutable: `ConstantFiber` (with copy-on-write auto-promotion), `IndexedFiber`, `DictFiber`, `DerivedFiber`, `PiecewiseFiber`, and `RestrictedFiber`. |
| **`FOL.jl`**        | Two-valued First-Order Logic AST (`true` / `false`, no `NULL` drift) providing symbolic notation rendering (`render`), dependency introspection (`free_vars`), capture-avoiding α-renaming `substitute`, bounded quantifiers (`∀`, `∃`, single-pass `∃!`), and recursive single- and multi-variable counterexample extraction (`find_counterexample`). |

### Structural Fill Modules (`src/fill/`)

| Module            | Role |
| :--- | :---------------- |
| **`Interval.jl`**    | *(Complete — `96` tests)* — Order-topological intervals (`HalfOpenInterval`, `ClosedInterval`, `OpenInterval`, `LeftOpenInterval`, unbounded rays), canonical `IntervalSet` Boolean algebra, Cartesian `IntervalBox`, and Allen's 13 temporal relations (`13 × 13` composition table). |
| **`Bags.jl`**        | *(Complete — `71` tests)* — Semiring-valued multisets (`AbstractCivicBag{T, M}`, `CivicBag{T, M}`) with zero eviction, `BagMultiplicityFiber`, commutative monoid (`+`) & distributive lattice (`∪`, `∩`) algebra, bottleneck kit quotients (`max_kits`), and Petri-net `fire_transition`. |

---

## Quickstart

Clone the repository and run the verification suite (`304` unit, boundary, and adversarial tests) from the project root:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=. test/runtests.jl
```

### Run the Operational & Stress Showcases (`sandbox/`)

```bash
# Domain Showcases
julia --project=. sandbox/nut_packaging_demo.jl
julia --project=. sandbox/medical_surgical_showcase.jl

# Subgrade Matrix & Stress Benchmarks
julia --project=. sandbox/set_combinatorics_stress.jl
julia --project=. sandbox/fiber_stress_test.jl
julia --project=. sandbox/fol_stress_test.jl

# Structural Fill Showcases & Stress Benchmarks
julia --project=. sandbox/interval_scheduling_showcase.jl
julia --project=. sandbox/interval_stress_test.jl
julia --project=. sandbox/bags_showcase.jl
julia --project=. sandbox/bags_stress_test.jl
```

---

## Minimal Example

```julia
include("src/Glass_Box.jl")
using .Glass_Box

ledger = ActiveLedger(:ShiftAudit)
t0 = record!(ledger; source=:BoundaryGate, operation=:init, signage="U_Rooms = {R101, R102}")

# 1. Carrier universe & external status fiber
U_Rooms = [:R101, :R102]
status0 = ConstantFiber{Symbol, Symbol}(:Dirty; label="status")
status  = promote_indexed(status0, U_Rooms, :R101, :Ready; ledger=ledger, parents=[t0]).value

# 2. First-order invariant: ∀r ∈ Booked.(status(r) = Ready)
booked = FiniteCivicSet([:R101, :R102]; label="Booked")
law    = ForAllFormula(:r, :Booked, EqualityAtom(FuncTerm(:status, VarTerm(:r)), ConstTerm(:Ready)))

# 3. Proof-carrying evaluation halts on Violation with exact witness & causal trail
res = evaluate_with_ledger(law, (Booked=booked, status=status, Ready=:Ready);
                           ledger=ledger, parents=[t0], note="Pre-check-in readiness gate")

println(res)
# => Violation(:FOLInvariantViolation, "Pre-check-in readiness gate (counterexample: r = R102)" | Rule: ∀r ∈ Booked.(status(r) = Ready) | Token #3)

println(lineage_trail(ledger, res.token_id))
```

---

## Documentation Index (`docs/`)

### Subgrade Architecture & API (`Phase 1`)
* **[Subgrade Architecture & Scaling Contracts](docs/subgrade_architecture.md)** — Core invariants, practical sizing bounds, and upstream contracts for building higher-order layers on top of Phase 1.
* **[Subgrade API Reference](docs/subgrade_api_reference.md)** — One-page index of all exported types and functions across `Provenance.jl`, `CivicSet.jl`, `CivicFiber.jl`, and `FOL.jl`.

### Structural Fill Architecture & API (`Phase 2`)
* **[Structural Fill Architecture Blueprint](docs/structural_fill_architecture.md)** — Order/quotient constructions, discrete topology, multisets, algebraic hierarchy, categories, and boundary composition.
* **[Structural Fill API Reference](docs/structural_fill_api_reference.md)** — Index of exported types, traits, and operations across `src/fill/`.

### Showcases & Stress Benchmarks
* **[Elk Grove Nut Sorting & QA Kernel](docs/showcases/elk_grove_nut_kernel.md)** — Exact `Rational{Int}` (`ℚ`) unit economics, sanitation fiber promotion, silo-reserve warnings, and USDA moisture violation witnesses.
* **[Regional Surgical Suite & Shift Operations](docs/showcases/surgical_suite_ops.md)** — Multi-universe `CompositeCivicSet` + `PiecewiseFiber` routing, bijective room proofs, `∃!` anesthesiologist checks, single- and multi-variable counterexamples, and 8-step causal lineage trees.
* **[Subgrade Stress Benchmarks](docs/showcases/subgrade_stress_notes.md)** — `5 × 5` set trait matrix (`100` operator paths), 6-fiber promotion stress tests, and 16-connective `FOL` substitution & counterexample verification.
* **[Temporal Interval & Provenance Ledger Showcase](docs/showcases/interval_scheduling.md)** — Half-open horizon carving, Allen `:meets` / `:overlaps` checks, exact $\mathbb{Q}$ proration, diamond DAG lineage, and `10,000`-slice stress benchmarks (`Interval.jl`).
* **[Multiset & Subgrade Integration Showcase](docs/showcases/bags_showcase.md)** — Battery `1//3`-box drift conservation, inn consumable rates & `FOL` shortfall witnesses, Petri-net room turnover `print_ledger` lineage, and prime-factorization `GCD`/`LCM` lattices (`Bags.jl`).

### Target Domain Blueprint (`Phase 2–4`: Hospitality / Inn Model)
* **[Inn Mathematical Foundations](docs/Inn_Mathematics/inn_mathematics.md)** — The 13 abstract algebra, topological, categorical, and logical structures motivating the higher-order layers.
* **[Inn Domain Model](docs/Inn_Mathematics/inn_model.md)** — Time-indexed partitions, half-open interval topology, and availability sheaf intersections.
* **[Inn System Specification](docs/Inn_Mathematics/inn_spec.md)** — Operational invariants, state transitions, and anti-corruption boundary gates.

---

## Repository Structure

```text
Glass_Box/
├─ Project.toml
├─ src/
│  ├─ Glass_Box.jl                      # Module wrapper
│  ├─ subgrade/
│  │  ├─ Provenance.jl                 # Causal DAG & railroad
│  │  ├─ CivicSet.jl                   # ZFC sets & traits
│  │  ├─ CivicFiber.jl                 # External fibers
│  │  └─ FOL.jl                        # Two-valued FOL AST
│  └─ fill/
│     └─ Interval.jl                   # Order topology, IntervalSet & Allen algebra
│     └─ Bags.jl                       # Semiring-valued multisets & Petri transitions
├─ test/
│  ├─ runtests.jl
│  ├─ subgrade_tests.jl                # 208 tests (Phase 1)
│  └─ fill_tests.jl                    # 96 tests (Phase 2)
├─ sandbox/
│  ├─ nut_packaging_demo.jl            # Nut sorting & ℚ margins
│  ├─ medical_surgical_showcase.jl     # Surgical suite DAG
│  ├─ interval_scheduling_showcase.jl  # Horizon carving & diamond DAG
│  ├─ bags_showcase.jl                 # Battery drift, Inn runway & Petri DAG
│  ├─ set_combinatorics_stress.jl      # 5×5 set matrix
│  ├─ fiber_stress_test.jl             # 6-fiber stress test
│  ├─ fol_stress_test.jl               # FOL & witness stress
│  ├─ interval_stress_test.jl          # Allen 13×13 & 10k-slice stress
│  └─ bags_stress_test.jl  
└─ docs/
   ├─ subgrade_architecture.md         # Phase 1 architecture & bounds
   ├─ subgrade_api_reference.md        # Phase 1 API reference
   ├─ structural_fill_architecture.md  # Phase 2 architecture blueprint
   ├─ structural_fill_api_reference.md # Phase 2 exported API index
   ├─ diagrams/                        # PNGs & plot scripts
   ├─ showcases/                       # Showcase walkthroughs
   └─ Inn_Mathematics/                 # Phase 2–4 blueprint
```

---

## Roadmap

![Five-Layer Concentric Kernel & F-Algebra Architecture](docs/diagrams/axiom_dependency_graph.png)

* **Phase 1: Subgrade** *(Complete — `v0.1.0`)* — Establish an immutable, domain-agnostic foundation of sets, external attribute projections, two-valued first-order logic, and causal provenance so every state change must prove its validity before committing (`208 / 208` tests).
* **Phase 2: Structural Fill** *(Under Construction - 167 tests passed)* — Build law-checked abstract algebraic structures (semigroups, monoids, groups, rings, etc.), higher-order constructions (bags, quotients, intervals, partitions, etc.), and clean compositional rules on top of the Subgrade.
* **Phase 3: Reinforcement** — Establish abstract expression trees and deterministic tree traversals (`cata` folds, transformations, and rewrites) over algebraic structures to evaluate calculations, audit provenance polynomials, and execute structured state transitions.
* **Phase 4: Domain Algebras** — Ground formal mathematics from foundational papers and textbooks into executable algebras, cross-referencing them directly into complete domain models starting with the Hospitality / Inn specification (`docs/Inn_Mathematics/`).
* **Phase 5: UI, System Boundaries & Automated Testing** — Drive user interfaces directly from kernel formulas, connect external systems (payments, HR/payroll, persistent storage) through strict boundary gates, and run automated chaos and agent harnesses that test invariants and learn from counterexamples.
