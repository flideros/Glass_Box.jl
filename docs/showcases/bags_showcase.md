# Multiset & Subgrade Integration Showcase (`sandbox/bags_showcase.jl`)

**`sandbox/bags_showcase.jl`** demonstrates how `CivicBag{T, M}` integrates with `CivicSet`, `CivicFiber`, `FOL`, and `Provenance` across four concrete domains.

![Bags.jl Resource Runway & Petri-Net Causal Ledger](../diagrams/bags_showcase.png)

## 1. Battery 3-Pack Conservation (`1//3` Drift) & Subgrade Fiber/FOL Proof
* **Rational Pack Accounting (`CivicBag{Symbol, Rational{Int}}`):** Subtracting `3 + 1//3` used boxes from `10` starting 3-packs yields `20//3` boxes (`20` cells), avoiding binary floating-point drift on thirds.
* **Mixed-SKU Conservation (`DictFiber` + `FOL.jl`):** Projecting `6` unopened 3-packs + `2` loose cells (`supp::FiniteCivicSet{Symbol}`) through `DictFiber(:AAA_3pack => 3, :AAA_cell => 1)` via `bag_fold` yields `20` cells and passes `FOL` positive-stock verification (`BagMultiplicityFiber`).

## 2. Inn Consumable Rates, Bottleneck Runway & `FOL` Stock Audit
* **Per-Night Rate Bag:** Scaling observed 6-night usage by `1//6` produces `CivicBag{Symbol, Rational{Int}}` rates (`bath_towel ↦ 5//2`, `coffee_pod ↦ 10//3`, `shampoo ↦ 1//2`).
* **Bottleneck Runway (`max_kits`):** Comparing linen closet stock (`40` towels, `42` pods, `15` shampoos) against per-night rates identifies `12` room-nights of runway (`coffee_pod` bottleneck).
* **Proof-Gated Forecast (`FOL.jl`):** Evaluating `∀sku ∈ U. demand(sku) ≤ stock(sku)` over 14 booked nights halts with `Violation` and extracts the exact shortfall witness (`counterexample: sku = coffee_pod`).

## 3. Petri-Net Room Turnover Workflow & Causal Ledger
* **`fire_transition` + `print_ledger`:** Consumes `⦃dirty_room ↦ 1, clean_towel ↦ 4, coffee_pod ↦ 2⦄` and produces `⦃ready_room ↦ 1, soiled_towel ↦ 4⦄` (`Token #2`); attempting a duplicate turnover halts cleanly with `Violation(:InsufficientBagResource)` (`Token #3`: `Insufficient resource 'clean_towel': required 4, available 0`) and verifies `NDJSON` round-trip serialization.

## 4. Prime-Factorization Lattice (`GCD` & `LCM`)
* Encoding `360 = 2³·3²·5` and `150 = 2·3·5²` as `CivicBag{Int, Int}` maps prime-factorization operations onto multiset lattice primitives: `f360 ∩ f150 = 30` (`gcd`), `f360 ∪ f150 = 1800` (`lcm`), and `f360 + f150 = 54000` (`360 × 150`).
