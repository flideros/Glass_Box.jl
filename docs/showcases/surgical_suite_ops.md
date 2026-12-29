# Showcase 2: Regional Surgical Suite & Anesthesiology Shift Operations

**Source Script:** `sandbox/medical_surgical_showcase.jl`  
![Surgical Suite Causal DAG & Three-Track Railroad](/home/frank/Documents/Projects/Glass_Box/docs/diagrams/surgical_suite_lineage.png)  
**Subgrade Primitives Exercised:** `BitCivicSet`, `FiniteCivicSet`, `PredicateSet`, `InfiniteGeneratorSet`, `CompositeCivicSet`, `ConstantFiber` $\to$ `IndexedFiber` promotion, `DictFiber`, `DerivedFiber`, `compose_fibers`, `pair_fibers`, `PiecewiseFiber`, `RestrictedFiber`, `has_fiber_key`, `FOL` (`∀`, `∃!`, `bijective_formula`), single- and multi-variable counterexamples, variadic `combine_results`, `lineage_trail`, and `export_ndjson` / `import_ndjson`.

---

## Operational Problem & Multi-Universe Model

A regional surgical wing coordinates operating rooms (`OR_1 .. OR_6`), perioperative staff (`Surgeons`, `Anesthesiologists`, `ScrubNurses`, `Techs`), sterilization readiness gates, and surgical case schedules across an 8-hour shift (`32` quarter-hour ticks).

Instead of mutable scheduling records, the kernel composes **five set representations** and **all six fiber representations** orthogonally:

* **Base Universes & Zero-Copy Audit Scope:**
  * `U_OR` (`BitCivicSet{Symbol}`): `{:OR_1, :OR_2, :OR_3, :OR_4, :OR_5, :OR_6}` with subsets `CardiacORs` and `NeuroORs`.
  * `U_Staff` (`BitCivicSet{Symbol}`): `{:DR_CHEN, :DR_PATEL, :DR_OKAFOR, :RN_SILVA, :RN_KIM, :TECH_DIAZ}`.
  * `SurgicalWingScope` (`CompositeCivicSet`): Zero-copy pointer tuple `(U_OR, U_Staff)` (`12` distinct entities) that narrows cleanly back to typed `BitCivicSet{Symbol}` via `civic_intersect(wing_scope, specialty_res.value)`.
  * `ShiftWindow_8h ∩ HourlyTicks`: Intersects a finite 32-tick `BitCivicSet` with a lazy `PredicateSet` (`t % 4 == 0`) to produce `[4, 8, 12, 16, 20, 24, 28, 32]`.
* **All Six External Fiber Representations:**
  * `or_status`: Starts as `ConstantFiber(:NeedsSterilization)` and promotes via `promote_indexed` + `set_fiber` (`Tokens #11 -> #12 -> #13`) so `:OR_1`, `:OR_2`, and `:OR_3` become `:SterileReady` while `:OR_4 .. :OR_6` remain `:NeedsSterilization`.
  * `staff_role` (`IndexedFiber`) + `role_rate` (`DictFiber` with `55//1` fallback) $\to$ `staff_wage` (`DerivedFiber` via `compose_fibers`) $\to$ `staff_profile` (`pair_fibers`, e.g., `(:Anesthesiologist, 400//1)`).
  * `WingTelemetry` (`PiecewiseFiber`): Combines `(or_status, staff_role)` into one heterogeneous coproduct fiber (`wing_telemetry(:OR_1) == :SterileReady`, `wing_telemetry(:DR_PATEL) == :Anesthesiologist`).
  * `restricted_status` (`RestrictedFiber`): Scopes `or_status` strictly to `SterileORs` (`has_fiber_key(:OR_1) == true`, `has_fiber_key(:OR_4) == false`).

---

## Formal Logical Gates (`FOL.jl`)

Three `FOL` invariants govern every surgical schedule:

1. **1-to-1 Bijective Room Assignment:** `bijective_formula(:assigned_or, :ActiveCases, :SterileORs)`
2. **Unique Lead Anesthesiologist per Case ($\exists!$):** $`\forall c \in \text{ActiveCases}.(\exists! \text{doc} \in \text{Anesthesiologists}.(\text{lead\_anest}(c) = \text{doc}))`$
3. **Sterile Suite Pre-Condition:** $`\forall c \in \text{ActiveCases}.(\text{status}(\text{assigned\_or}(c)) = \text{SterileReady})`$

---

## Execution Trace: Three Operational Scenarios Across All Three Tracks

### Scenario A: Morning Schedule (`3` Cases $\to$ `OR_1, OR_2, OR_3`) $\implies$ `Valid` $\to$ `Warning`
* **Outcome:** All three `FOL` proofs evaluate to `Valid` (`Tokens #17, #18, #19`) and merge in one flat step via **variadic `combine_results(res_bij, res_anest, res_gate)`**.
* **Trauma Reserve Check:** Because all `3` sterile ORs are booked (`0` spare trauma buffer), the merge step emits **`Warning(:ScheduleCommitted, [:ZeroTraumaReserve])`** (`Token #20`, Step 7), committing the valid morning schedule with an active reserve advisory.

### Scenario B: Unsterile Emergency Add-On (`:CASE_104` $\to$ `:OR_4`) $\implies$ `Violation` (Single Witness)
* **Outcome:** `sterile_gate_law` fails immediately (`Token #21`, Step 8) with **`Violation(:UnsterileSuiteViolation)`** and exact witness **`counterexample: c = CASE_104`**, halting before any schedule state mutates.

### Scenario C: Double-Booking Collision (`:CASE_101` & `:CASE_104` $\to$ `:OR_1`) $\implies$ `Violation` (Multi-Variable Witness)
* **Outcome:** `case_to_or_law` fails injectivity (`Token #22`, Step 8) with **`Violation(:DoubleBookedSuiteViolation)`** and recursive two-variable witness **`counterexample: x = CASE_101, y = CASE_104`**.

---

## 8-Step Causal Load Path & `NDJSON` Replay

Calling `lineage_trail(ledger, 21)` traces `Violation #21` backward through **8 topological strata**:

* **Step 8 (`#21` Violation):** `sterile_gate_law` blocked (`c = CASE_104`)
* **Step 7 (`#20` Warning):** `trauma_reserve_check` (`parents: 17, 18, 19`)
* **Steps 6 & 3 (`#17, #18, #19` Valid):** Parallel `FOL` proofs over `SterileORs` and `Anesthesiologists`
* **Steps 5 & 2 (`#14` filter, `#16` pre-image):** Derived domain subsets
* **Steps 4 $\to$ 3 $\to$ 2 (`#13 -> #12 -> #11`):** Copy-on-write sterilization updates on `or_status`
* **Step 1 (`#1, #2` BoundaryGate):** Root universe registrations (`U_OR`, `U_Staff`)

`verify_dag(ledger)` confirms acyclic parentage, monotonic step depth, and UTC chronological ordering (`child.timestamp >= parent.timestamp`), and `import_ndjson(export_ndjson(ledger))` replays all `22` tokens cleanly.
