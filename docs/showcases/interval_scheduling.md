# Phase 2 Showcase & Stress Benchmark: Interval Algebra & Provenance Ledger

**Runnable Scripts:**

* Operational Showcase: [`sandbox/interval_scheduling_showcase.jl`](../../sandbox/interval_scheduling_showcase.jl)
* Scale & Relational Stress Benchmark: [`sandbox/interval_stress_test.jl`](../../sandbox/interval_stress_test.jl)

![Interval Carving & Causal Provenance DAG](../diagrams/interval_scheduling_showcase.png)

---

## 1. Operational Walkthrough (`interval_scheduling_showcase.jl`)

This showcase demonstrates how `src/fill/Interval.jl` builds directly on **Phase 1 (`Subgrade`)**—combining order-topological intervals, Allen's 13 temporal relations, two-valued `FOL` invariant gates, and an append-only `ActiveLedger`:

1. **Horizon Carving (`[Stage 1]`):** Starts from `JuneHorizon` (`[2026-06-01, 2026-07-01)`), unions two existing commitments (`Res_101` `[06-10, 06-15)` and `HVAC_Outage` `[06-18, 06-20)`), and subtracts them via `civic_diff` to yield three canonical disjoint windows:
   $$[2026\text{-}06\text{-}01, 2026\text{-}06\text{-}10) \;\sqcup\; [2026\text{-}06\text{-}15, 2026\text{-}06\text{-}18) \;\sqcup\; [2026\text{-}06\text{-}20, 2026\text{-}07\text{-}01)$$
2. **Exact Seam Verification & Accrual Proration (`[Stage 2]`):** Evaluates `Res_102` (`[2026-06-15, 2026-06-18)`), confirming `allen_relation(Res_101, Res_102) == :meets` (zero gap, zero overlap), passing the `FOL` availability invariant (`Valid(true | Token #7)`), and folding slice lengths into exact `Rational{Int}` revenue (`720//1`, `$720.00`).
3. **Counterexample-Driven Rejection & Diamond DAG Lineage (`[Stage 3]`):** Evaluates `Res_103_Conflict` (`[2026-06-14, 2026-06-17)`), which overlaps `Res_101` (`:overlaps`). `FOL.jl` halts on `Violation(:FOLInvariantViolation)` with the exact witness `d = 2026-06-14`.
   * **Ledger Structure vs. Lineage Presentation:** The underlying `ActiveLedger` stores **10 unique DAG nodes** (`#1..#10`), sharing upstream ancestors (`#1 JuneHorizon` and `#5 open_windows`) by token ID, whereas `lineage_trail` recursively unrolls each parent branch into a human-readable proof tree.
4. **Forensic `NDJSON` Replay (`[Stage 4]`):** Verifies topological DAG acyclicity (`verify_dag`) and round-trips all 10 tokens through `export_ndjson` / `import_ndjson`.
5. **Order Topologies & Cartesian Boxes (`[Stage 5]`):** Demonstrates unbounded rays (`RightRayInterval` / `LeftRayInterval` over `Date`), inclusive `ClosedInterval` tolerances, dense `Rational{Int}` single-point punctures (`[1//1, 3//2) ⊔ (3//2, 2//1)`), and 2D `IntervalBox` membership.

---

## 2. Scale & Relational Stress Benchmark (`interval_stress_test.jl`)

`sandbox/interval_stress_test.jl` exercises `Interval.jl` across five automated stress suites:

| Benchmark | Coverage | Result |
| :--- | :--- | :--- |
| **1. `4 × 4` Topology Matrix** | `HalfOpen`, `Closed`, `Open`, `LeftOpen` across `DiscreteTopology` (`Int`) and `DenseTopology` (`Rational{Int}`), including `==`/`hash` invariants | **48 pairs passed** |
| **2. Allen `13 × 13` Transitivity** | All `169` cells of `allen_compose` checked for converse duality (`allen_converse`), plus `1,254` randomized concrete interval triples | **169 cells + 1,254 triples passed** |
| **3. `10,000`-Slice Timeline** | Shuffled `10,000`-slice coalescing, `2,500`-gap carving (`civic_diff`), Boolean complement conservation (`A ∪ (H \ A) = H`), and `fold_slices` | **10,000 slices / 2,501 fragments passed** |
| **4. Dense Punctures & Rays** | Multi-puncture `Rational{Int}` intervals (`1//4`, `1//2`, `3//4` removed) and unbounded `Date` rays | **Passed** |
| **5. `4D IntervalBox` & DAG** | `IntervalBox{4, Rational{Int}}` intersection and `ActiveLedger` causal verification | **Passed** |
