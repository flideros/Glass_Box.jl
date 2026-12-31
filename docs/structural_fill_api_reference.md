# Phase 2: Structural Fill API Reference

One-page index of exported types, traits, constructors, and operations across `src/fill/`. Every checked constructor and set-algebra combinator accepts optional `ledger::AbstractLedger = NullLedger()` and `parents::Vector{UInt64} = UInt64[]` keywords and returns a `CivicResult{T}` (`Valid`, `Warning`, or `Violation`).

---

![Generic Type Hierarchy (<: AbstractCivicSet{T})](diagrams/civicset_type_hierarchy.png)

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
