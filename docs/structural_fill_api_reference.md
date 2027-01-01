# Phase 2: Structural Fill API Reference

One-page index of exported types, traits, constructors, and operations across `src/fill/`. Every checked constructor and set-algebra combinator accepts optional `ledger::AbstractLedger = NullLedger()` and `parents::Vector{UInt64} = UInt64[]` keywords and returns a `CivicResult{T}` (`Valid`, `Warning`, or `Violation`).

---

![Generic Type Hierarchy (AbstractCivicBag{T, M} & AbstractCivicSet{T})](diagrams/civicset_type_hierarchy.png)

## 1. `src/fill/Interval.jl` — Order Topology, Interval Sets & Allen Algebra

### Domain Topology Traits & Endpoint Hygiene

| Symbol | Signature / Type | Role |
| :--- | :--- | :--- |
| **`DomainTopologyTrait`** | `abstract type DomainTopologyTrait end` | Base trait distinguishing discrete step domains from dense ordered domains. |
| **`DiscreteTopology`** | `struct DiscreteTopology <: DomainTopologyTrait` | Assigned to `Integer` and `Date` (`IsFinite == FiniteTrait`). |
| **`DenseTopology`** | `struct DenseTopology <: DomainTopologyTrait` | Default trait for `Float64`, `Rational`, `DateTime`, etc. (`IsFinite == InfiniteTrait`). |
| **`domain_topology`** | `domain_topology(::Type{T})` | Trait dispatch hook (`DiscreteTopology()` vs. `DenseTopology()`). |
| **`atomic_step`** | `atomic_step(::Type{T})` | Returns atomic step unit (`oneunit(T)` for integers, `Day(1)` for `Date`). |
| **`validate_endpoint`** | `validate_endpoint(x)::Bool` | Rejects `NaN` on floating-point types. |
| **`normalize_endpoint`** | `normalize_endpoint(x)` | Normalizes `-0.0` to `+0.0` for consistent `==` and `hash`. |
| **`can_step_forward`** | `can_step_forward(x)::Bool` | Guards `x < typemax(T)` before stepping discrete endpoints. |

---

### Order-Topological Interval Types (`<: AbstractCivicSet{T}`)

| Type | Notation | Membership & Emptiness |
| :--- | :--- | :--- |
| **`AbstractCivicInterval{T}`** | Supertype | Base abstract type for all single connected intervals over `T`. |
| **`HalfOpenInterval{T}`** | $[s, e)$ | $s \le x < e$; empty iff $s \ge e$. Primary timeline & partition interval. |
| **`ClosedInterval{T}`** | $[s, e]$ | $s \le x \le e$; empty iff $s > e$ ($[s, s]$ is a singleton $\{s\}$). |
| **`OpenInterval{T}`** | $(s, e)$ | $s < x < e$; empty iff $s \ge e$ (or no step between $s, e$ on `DiscreteTopology`). |
| **`LeftOpenInterval{T}`** | $(s, e]$ | $s < x \le e$; empty iff $s \ge e$. |
| **`LeftRayInterval{T}`** | $(-\infty, e)$ / $(-\infty, e]$ | $x < e$ or $x \le e$; unbounded below (`IsFinite == InfiniteTrait`). |
| **`RightRayInterval{T}`** | $[s, +\infty)$ / $(s, +\infty)$ | $s \le x$ or $s < x$; unbounded above (`IsFinite == InfiniteTrait`). |
| **`empty_interval`** | `empty_interval(::Type{T})` | Canonical empty interval over `T`. |

---

### Provenance-Aware Interval Constructors (`-> CivicResult`)

| Function | Signature | Behavior |
| :--- | :--- | :--- |
| **`half_open_interval`** | `half_open_interval(s, e; label="", ledger=NullLedger(), parents=UInt64[])` | Validates endpoints (`!isnan`, `s <= e`), records token, returns `Valid(HalfOpenInterval)` or `Violation`. |
| **`closed_interval`** | `closed_interval(s, e; label="", ledger=NullLedger(), parents=UInt64[])` | Validated constructor for `ClosedInterval`. |
| **`open_interval`** | `open_interval(s, e; label="", ledger=NullLedger(), parents=UInt64[])` | Validated constructor for `OpenInterval`. |
| **`left_open_interval`** | `left_open_interval(s, e; label="", ledger=NullLedger(), parents=UInt64[])` | Validated constructor for `LeftOpenInterval`. |

---

### Boundary Introspection & Single-Interval Geometry

| Function | Signature | Role |
| :--- | :--- | :--- |
| **`is_left_bounded` / `is_right_bounded`** | `(I::AbstractCivicInterval)::Bool` | Returns `false` for `LeftRayInterval` / `RightRayInterval`, `true` otherwise. |
| **`is_left_closed` / `is_right_closed`** | `(I::AbstractCivicInterval)::Bool` | Introspects endpoint openness/closedness. |
| **`left_endpoint` / `right_endpoint`** | `(I::AbstractCivicInterval)::T` | Extracts the left or right boundary value. |
| **`to_half_open`** | `to_half_open(I)::HalfOpenInterval{T}` | Normalizes any bounded `DiscreteTopology` interval into `[s', e')` (guards `typemax` overflow). |
| **`measure`** | `measure(I)` | Geometric span `stop - start` (`0` when empty, `Inf` for rays). |
| **`split_at`** | `split_at(I, m) -> (left, right)` | Splits `I` at point `m` into disjoint `(left, right)` pieces satisfying `left ⊔ right == I`. |
| **`coalesce_intervals`** | `coalesce_intervals(A, B; ledger, parents)` | Merges touching/overlapping intervals into `Valid(hull(A, B))`, or returns `Violation(:DisjointIntervals)`. |
| **`hull`** | `hull(A, B)::AbstractCivicInterval{T}` | Smallest single connected interval containing both `A` and `B`. |
| **`interval_intersect`** | `interval_intersect(A, B)::AbstractCivicInterval{T}` | Exact boundary-aware intersection across any mix of open, closed, half-open, and ray topologies. |

---

### Allen's Temporal Interval Algebra (`Allen, 1983`)

| Symbol / Function | Signature | Role |
| :--- | :--- | :--- |
| **`ALLEN_RELATIONS`** | `NTuple{13, Symbol}` | All 13 JEPD relations: `:before`, `:after`, `:meets`, `:met_by`, `:overlaps`, `:overlapped_by`, `:starts`, `:started_by`, `:during`, `:contains`, `:finishes`, `:finished_by`, `:equals`. |
| **`allen_relation`** | `allen_relation(A, B)::Symbol` | Classifies two non-empty bounded intervals into their exact Allen relation. |
| **`allen_converse`** | `allen_converse(r::Symbol)::Symbol` | Returns the converse relation $r^{-1}$ (e.g., `:meets -> :met_by`). |
| **`allen_disjoint` / `allen_overlaps`** | `(A, B)::Bool` | `true` iff `A` and `B` have empty intersection (`:before`, `:after`, `:meets`, `:met_by`) or non-empty overlap. |
| **`allen_compose`** | `allen_compose(r1, r2)::FiniteCivicSet{Symbol}` | Exact `13 × 13` relational transitivity composition $r_1 \circ r_2$. |

---

### Canonical `IntervalSet{T}` & Multi-Dimensional `IntervalBox{N, T}`

| Symbol / Function | Signature | Role |
| :--- | :--- | :--- |
| **`IntervalSet{T}`** | `IntervalSet(intervals; label="")` | `<: AbstractCivicSet{T}`. Canonical sorted union of disjoint, maximally coalesced `AbstractCivicInterval{T}` slices. |
| **`slices`** | `slices(S::IntervalSet)::Vector{AbstractCivicInterval{T}}` | Returns the canonical sorted slice vector. |
| **`fold_slices`** | `fold_slices(f, S::IntervalSet; init)` | Zero-allocation fold `f(acc, slice)` across canonical slices without expanding points. |
| **`civic_union`** | `civic_union(A, B; ledger, parents)` | Closed Boolean union `Valid(IntervalSet{T})` with automatic seam coalescing. |
| **`civic_intersect`** | `civic_intersect(A, B; ledger, parents)` | Closed Boolean intersection `Valid(IntervalSet{T})`. |
| **`civic_diff`** | `civic_diff(A, B; ledger, parents)` | Closed Boolean set difference `Valid(IntervalSet{T})`. |
| **`civic_symdiff`** | `civic_symdiff(A, B; ledger, parents)` | Closed Boolean symmetric difference `Valid(IntervalSet{T})`. |
| **`civic_complement`** | `civic_complement(A, horizon; ledger, parents)` | Relative complement `horizon \ A` as `Valid(IntervalSet{T})`. |
| **`common_refinement`** | `common_refinement(A, B)::IntervalSet{T}` | Finest shared slice grid obtained by splitting at all boundary points of `A` and `B`. |
| **`IntervalBox{N, T}`** | `IntervalBox(axes...; label="")` | `<: AbstractCivicSet{NTuple{N, T}}`. $N$-dimensional Cartesian hyperrectangle $I_1 \times \dots \times I_N$. |
| **`box_intersect`** | `box_intersect(A, B)::IntervalBox{N, T}` | Component-wise hyperrectangle intersection. |

---

## 2. `src/fill/Bags.jl` — Semiring-Valued Multisets, Lattice & Petri Transitions

### Generic Types, External Projections & Extension Points

| Symbol | Signature / Type | Role |
| :--- | :--- | :--- |
| **`AbstractCivicBag{T, M}`** | `abstract type AbstractCivicBag{T, M} end` | Peer abstract root for multisets over carrier `T` with multiplicities in an ordered additive monoid/semiring `M`. |
| **`CivicBag{T, M}`** | `<: AbstractCivicBag{T, M}` | Canonical sparse multiset pairing a synchronized `FiniteCivicSet{T}` support with `Dict{T, M}` counts (strictly evicting `zero(M)`). |
| **`BagMultiplicityFiber{T, M}`** | `<: AbstractCivicFiber{T, M}` | External total projection $x \mapsto m_B(x)$ returning `zero(M)` outside `supp(B)` (`fiber_eval` hook for `FOL.jl`). |
| **Custom Bag Subtypes** | `support(B)`, `multiplicity(B, x)`, `IsFinite(B)`, `IsCountable(B)` | Minimal extension contract for custom bag representations to inherit all lattice, fold, quotient, and transition ops. |
| **Custom Number Types `M`** | `zero`, `iszero`, `+`, `-`, `*`, `==`, `hash`, `<` (`fld` optional) | Any user-defined struct works automatically as a multiplicity or scalar without subtyping `Base.Number`. |

---

### Constructors, Introspection & Pure Multiset Algebra

| Function / Operator | Signature | Behavior & Laws |
| :--- | :--- | :--- |
| **`CivicBag` / `empty_bag`** | `CivicBag(pairs_or_items; label="")`, `empty_bag(T, M=Int)` | Accumulates duplicate positive entries, normalizes `-0.0`, evicts zeros, and rejects `NaN` or $m < 0$. |
| **`support` / `multiplicity_fiber`** | `support(B)`, `multiplicity_fiber(B)` | Returns the positive `FiniteCivicSet{T}` support and external `BagMultiplicityFiber{T, M}`. |
| **`multiplicity` / `count`** | `multiplicity(B, x)`, `count(x, B)` | Per-element count $m_B(x)$ (`zero(M)` if absent or mismatched type). |
| **`cardinality`** | `cardinality(B)::M` | Total multiplicity $\sum_{x \in \mathrm{supp}(B)} m_B(x)$ across the bag. |
| **`A + B` / `A ∪ B` / `A ∩ B` / `setdiff`** | `+(A, B)`, `union(A, B)`, `intersect(A, B)`, `setdiff(A, B)` | Commutative monoid sum (`+`), join semilattice (`max`), meet semilattice (`min`), and truncated monus ($\max(0, a - b)$). |
| **`k * B` / `B * k`** | `*(k, B)`, `*(B, k)` | Left/right scalar scaling (`R = typeof(k * zero(M))`); `0 * B == empty_bag(T, R)`. |
| **`is_subbag`** | `is_subbag(A, B)::Bool` | Subbag partial order $A \sqsubseteq B \iff \forall x \in \mathrm{supp}(A).\; m_A(x) \le m_B(x)$. |
| **`bag_fold` / `filter_bag`** | `bag_fold(f, B; op=+, init)`, `filter_bag(p, B)` | Universal free commutative monoid fold $\sum m_B(x) \cdot f(x)$ and predicate restriction. |
| **`max_kits`** | `max_kits(stock, recipe)` | Bottleneck capacity $\min_{x \in \mathrm{supp}(\text{recipe})} \text{stock}[x] / \text{recipe}[x]$ (`fld` when applicable, exact `/` otherwise). |

---

### Provenance-Tracked Combinators & Petri Transitions (`-> CivicResult`)

| Function | Signature | Behavior & Provenance |
| :--- | :--- | :--- |
| **`civic_bag`** | `civic_bag(items; label="", ledger=NullLedger(), parents=[])` | Checked constructor returning `Valid(B, tok)` or `Violation(:NegativeMultiplicity, ...)`. |
| **`bag_sum` / `bag_union` / `bag_intersect` / `bag_diff` / `bag_scale`** | `bag_*(A, B; ledger, parents, note)` | Emits `Valid` or `Violation(:NegativeScalar)` with canonical signage and causal parent links. |
| **`fire_transition`** | `fire_transition(stock, pre, post; ledger, parents, note)` | Executes $\text{stock}' = (\text{stock} \setminus \text{pre}) + \text{post}$ iff `is_subbag(pre, stock)`; halts with `Violation(:InsufficientBagResource)` and deterministic deficit witness if short. |
