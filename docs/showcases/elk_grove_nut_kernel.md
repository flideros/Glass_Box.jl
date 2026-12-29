# Showcase 1: Central Valley Nut Sorting, Packaging & QA Kernel (`Elk Grove Plant`)

**Source Script:** `sandbox/nut_packaging_demo.jl`  
**Diagram:** 

![Elk Grove Causal DAG & Three-Track Railroad](/home/frank/Documents/Projects/Glass_Box/docs/diagrams/elk_grove_causal_dag.png)
  
**Subgrade Primitives Exercised:** `BitCivicSet`, `CompositeCivicSet`, `ConstantFiber` $\to$ `IndexedFiber` promotion, `DerivedFiber`, `pair_fibers`, `civic_preimage`, `FOL` (`∀`, `∃!`, `bijective_formula`), `Rational{Int}` ($\mathbb{Q}$) exact margins, variadic `combine_results`, `and_then`, `ActiveLedger`, `lineage_trail`, and `export_ndjson` / `import_ndjson`.

---

## Operational Problem & Domain Model

A nut-processing and packaging facility in Elk Grove, California receives incoming harvest silo lots (`Almond`, `Walnut`, `Pistachio`), verifies USDA moisture tolerances and line allergen sanitation swabs, routes orders across automated packaging lines, and computes SKU profit margins.

Rather than storing status flags and dollar values inside mutable row objects, the kernel separates **entity identity** from **external projections** and **logical gates**:

* **Three Orthogonal Base Universes:**
  * `U_Lots` (`BitCivicSet{Symbol}`): `{:LOT_ALM_NP23, :LOT_WAL_CHANDLER, :LOT_PIST_KERMAN, :LOT_ALM_BUTTE}`
  * `U_SKUs` (`FiniteCivicSet{Symbol}`): `{:SKU_1LB_RETAIL_TIN, :SKU_25LB_BULK_BOX, :SKU_TRAIL_MIX_POUCH}`
  * `U_Lines` (`BitCivicSet{Symbol}`): `{:LINE_A_ROAST, :LINE_B_BULK, :LINE_C_POUCH}`
* **Zero-Copy Plant Audit Scope (`CompositeCivicSet`):** Joins all three typed universes (`ElkGrovePlantScope(children=3)`, `10` distinct entities) without boxing elements or duplicating storage.
* **Copy-On-Write Sanitation Fiber (`ConstantFiber` $\to$ `IndexedFiber`):** `line_qa` initializes uniformly as `:WashdownRequired` (`ConstantFiber`) and promotes via `promote_indexed` and `set_fiber` as lines pass swab QA (`:LINE_A_ROAST` and `:LINE_B_BULK` become `:AllergenCleared`, while `:LINE_C_POUCH` remains `:WashdownRequired`).
* **Exact Rational Economics ($\mathbb{Q}$):** `sku_price`, `pkg_cost`, and `raw_cost_lb` (`320//100`) are stored as `Rational{Int}` fibers. `net_margin_lb` is a `DerivedFiber` (`sku -> sku_price(sku) - pkg_cost(sku) - raw_cost_lb`) yielding exact fractions (`11//5`, `13//20`, `17//10`) with zero IEEE-754 floating-point drift.

---

## Formal Logical Gates (`FOL.jl`)

Before any production run can allocate inventory, four `FOL` invariants must evaluate to `true` under `evaluate_with_ledger`:

1. **USDA Moisture Spec:** $`\forall x \in \text{CandidateLots}.(\text{le\_max\_moisture}(\text{moisture\_pct}(x), 50/1000))`$
2. **Allergen Sanitation Gate:** $\forall l \in \text{AssignedLines}.(\text{line\_qa}(l) = \text{AllergenCleared})$
3. **1-to-1 Line Routing Bijection:** `bijective_formula(:route_line, :ActiveOrders, :ClearedLines)`
4. **Unique QA Supervisor Assignment:** $`\forall o \in \text{ActiveOrders}.(\exists! \text{sup} \in \text{QASupervisors}.(\text{order\_sup}(o) = \text{sup}))`$

All three run-level gates execute in parallel and merge via **variadic `combine_results(r_moist, r_sanit, r_sup)`**, which chains into the silo-reserve and profit step via `and_then`.

---

## Execution Trace: Two Contrasting Production Runs

### Run 1: Almond Retail + Bulk on Cleared Lines A & B (`Warning`)
* **Input:** `42,000 lbs` allocated from `:LOT_ALM_NP23` (`50,000 lbs` available, `46//1000` moisture) across `:LINE_A_ROAST` and `:LINE_B_BULK`.
* **Outcome:** All three hard `FOL` gates pass (`Valid`). Inside `and_then`, the kernel calculates exact total profit (`70700//1` = `$70,700.00`) and blended margin (`101//60` $/lb), then detects that remaining silo reserve is `(50_000 - 42_000) // 50_000 = 8 // 50` (`16.0% < 20%` target).
* **Result:** Commits state on the **`Warning`** track (`Token #11`, `warnings=[:LowSiloReserve]`), preserving the advisory flag without blocking valid production.

### Run 2: High-Moisture Pistachio Lot on Uncleared Line C (`Violation`)
* **Input:** `10,000 lbs` from `:LOT_PIST_KERMAN` (`54//1000` moisture > `50//1000` USDA limit) routed to `:LINE_C_POUCH` (`:WashdownRequired`).
* **Outcome:** `qc_moisture_law` fails immediately (`Token #12`, `Violation(:MoistureSpecViolation)`) with counterexample `x = LOT_PIST_KERMAN`, and `sanitation_law` independently records `Violation(:AllergenContaminationRisk)` (`Token #13`, `counterexample: l = LINE_C_POUCH`).
* **Result:** `combine_results` halts on the **`Violation`** track—zero inventory is deducted, and `lineage_trail(ledger, 12)` traces the failure directly back to `Step 1` (`BoundaryGate.register_lots`, `Token #1`).

---

## Forensic Audit & `NDJSON` Replay

At the end of the shift, `verify_dag(ledger)` confirms acyclic parent edges, monotonic step depth, and UTC chronology across all `14` tokens (`11` `Valid`, `1` `Warning`, `2` `Violation`), and `import_ndjson(export_ndjson(ledger))` verifies lossless round-trip serialization.
