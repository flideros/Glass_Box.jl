# Mathematical Foundations & Architectural Innovations of the Inn Model

This document catalogs the **13 mathematical structures** operating inside the `Inn` universe and explains the specific domain innovations each structure makes possible—without implementation details.

---

## Part 1: The Six Abstract Algebra Structures

### 1. Boolean Set Algebras (`Halmos, 1960`)
* **Where It Lives:** The pairwise-disjoint carrier universes ($U_R, U_G, U_S, U_{\text{amen}}$) and $N$-way partitions ($\mathcal{P}_R, \mathcal{P}_G, \mathcal{P}_S$).
* **The Innovation:** Capacity is never stored as a mutable integer counter that can drift out of sync. Because `:Available`, `:Booked`, and `:OutOfOrder` form a strict disjoint partition ($A(t) \sqcup B(t) \sqcup O(t) = U_R$), double-booking is structurally impossible and true sellable capacity ($\lvert U_R \setminus O(t) \rvert$) is always derived directly from set cardinality.

### 2. Total Order & Half-Open Interval Algebra (`Allen, 1983`)
* **Where It Lives:** The discrete timeline $(T, \le)$ bounded by fiscal epochs $H_k = [t_k, t_{k+1})$ and the interval algebra $`\mathcal{I}_{H_k} = \{ [s, e) \mid t_k \le s < e \le t_{k+1} \}`$.
* **The Innovation:** Half-open topology ($s \in [s, e)$ and $`e \notin [s, e)`$) eliminates off-by-one boundary bugs completely—back-to-back check-outs and check-ins meet cleanly at $t = e$ with zero overlap, and splitting any interval at point $m$ tiles $[s, m) \sqcup [m, e) = [s, e)$ without gaps.

### 3. Cartesian Products ($\times$) & Stratified Coproducts ($\sqcup$)
* **Where It Lives:** `RoomType` definitions ($`\tau = \text{Beds} \times \text{Bath} \times \text{Kitchen} \times \text{Access} \times \text{Tech}`$), `PricingUniverse` ($`\Omega_{\text{price}} \subseteq \mathcal{P}(U_R) \times \mathcal{P}(U_{\text{amen}})`$), the stratified amenity universe ($U_{\text{amen}}^{\text{fixed}} \sqcup U_{\text{amen}}^{\text{purch}}$), and the five-way `TransactionSet` ($\mathcal{T} = T_{\text{bookings}} \sqcup T_{\text{ancillary}} \sqcup T_{\text{maintenance}} \sqcup T_{\text{purchases}} \sqcup T_{\text{payroll}}$).
* **The Innovation:**
  * Sleeping capacity and bed counts derive automatically from $\text{Beds}_{\kappa(r)}$ rather than hardcoded integer columns.
  * Pairing room subsets with amenity subsets in $\Omega_{\text{price}}$ prices both room stays ($R_j \neq \emptyset$) and direct standalone hotel sales ($R_j = \emptyset$) under one unified structure.
  * Tagging discrete commercial and asset events inside a coproduct keeps continuous time partitions free of compound status bloat (`:BookedPendingPayment`).

### 4. Partial Monoid Actions (`Eilenberg, 1974`)
* **Where It Lives:** State-transition morphisms (`initiate_booking`, `check_in`, `place_out_of_order!`).
* **The Innovation:** Operations compose associatively *only* when every First-Order and Higher-Order Logic guard holds; otherwise, the transition is undefined (`Violation`) and leaves the certified state untouched.

### 5. Commutative Spatio-Temporal Monoids ($\oplus$ and $\otimes$)
* **Where It Lives:** Tier 3 composition across properties ($\Sigma_A \oplus \Sigma_B$) and across bounded fiscal epochs ($\Sigma_{H_1} \otimes \Sigma_{H_2}$).
* **The Innovation:**
  * **Spatial Pullback ($\oplus$):** Merges disjoint properties into a single regional hospitality portfolio without changing the underlying algebra.
  * **Temporal Epoch Gluing ($\otimes$):** Partitions multi-year history into self-contained fiscal epochs (capping live active memory at roughly a trailing year) while allowing any contiguous or non-contiguous combination of periods to be assembled on demand—with cross-year stays split cleanly into epoch-closed transactions at purchase time.

### 6. Causal Provenance DAGs & Semirings (`Green, Karvounarakis & Tannen, 2007`)
* **Where It Lives:** The self-citing `ActiveLedger` causal graph recording state transitions and governing mathematical rules (`Phase 1: Provenance.jl`), plus algebraic semiring polynomial projections ($\mathbb{N}[X]$) in `Phase 2–3`.
* **The Innovation:** Every certified state carries an auditable causal proof tree showing *which* sets were combined and *which* axioms validated the move—eliminating separate, disconnected audit logs.
* **End-to-End Audit Integrity:** Pairing discrete event records with the append-only `ProvenanceToken` DAG ties every state transition directly to its governing `FOL` invariant and originating boundary inputs—preventing unverified state changes and post-hoc ledger tampering.

---

## Part 2: The Seven Topological, Categorical & Logical Pillars

### 7. Lower-Limit (Half-Open) Topology on Discrete Time
* **The Innovation:** Treating $[s, e)$ as simultaneously closed and open in discrete time allows the schedule to split *only* at actual event boundaries and coalesce adjacent identical slices—avoiding massive, sparse calendar grids.

### 8. Constructible Piecewise-Constant Sheaves (`Mac Lane & Moerdijk, 1992`)
* **Where It Lives:** The time-indexed partitions (`RoomPartition`, `GuestPartition`, `StaffPartition`, `PricingUniverse`), which exist strictly as functions mapping slices $I_k \subseteq H_k$ to partitions ($I_k \mapsto \text{Part}$).
* **The Innovation:** Multi-day availability queries require zero loops or overlap searches—continuous availability over $[s, e)$ reduces directly to the set intersection $\bigcap_{I_k \subseteq [s, e)} A(I_k)$.

### 9. Discrete Fiber Bundles ($\pi : E \to B$)
* **Where It Lives:** Tier 1 attribute maps ($\kappa, \sigma$ attached directly beneath $U_R$, and $\rho, \text{auth}, w$ attached directly beneath $U_S$).
* **The Innovation:** Base elements remain lightweight, immutable symbols (`isbits` handles) while rich domain attributes attach cleanly beneath them—allowing future fibers (such as a Customer Fiber over $U_G$) to plug in without altering any partition or transition law.

### 10. Categorical Pullbacks / Sheaf Overlays ($\Sigma_{\text{price}} \times_H \Sigma$)
* **Where It Lives:** Overlaying the federated `PricingUniverse` onto occupied `Inn` slices across shared horizon $H_k$.
* **The Innovation:** Isolates volatile market pricing from operational inventory while enabling exact yield and promotional discount-leakage analysis (comparing theoretical rack value against realized settled cash) at analysis time without mutating operational state.

### 11. Catamorphisms (`cata` Folds — `Meijer, Fokkinga & Paterson, 1991`)
* **Where It Lives:** Accrual P&L, deferred revenue proration, checkout folio aggregation, three-way labor variance, and Asset Remaining Useful Life (RUL).
* **The Innovation:** All financial, operational, and engineering reports emerge as pure read-only folds over existing slices and stratified transactions—eliminating separate reporting schemas and materialized summary tables.

### 12. Explicit Anti-Corruption Boundary Morphisms
* **Where It Lives:** The five logical boundary gates isolating Pricing, Payment Settlement, Housekeeping (`:Ready`), Privacy-by-Design HR/Payroll (opaque `U_S` IDs with zero PII), and external UI/AI consumers.
* **The Innovation:** External operational complexity never bleeds into the core set algebra—for example, housekeeping manages its own internal cleaning workflow and interacts with the `Inn` strictly through the `:Ready` gate and the `:OutOfOrder -> :Dirty` safety postcondition.

### 13. First-Order & Higher-Order Logic (`FOL` / `HOL`) Gluing Invariants
* **Where It Lives:** The coupling laws binding partitions, fibers, and transactions (such as 1-to-1 room–occupant parity $\lvert B(t) \rvert = \lvert G_{\text{res}}(t) \rvert + \lvert G_{\text{in}}(t) \rvert$, commercial hold coverage, trainee co-signing supervision, and atomic `place_out_of_order!` guest relocation).
* **The Innovation:** Business rules are expressed as declarative logical implications rather than imperative `if/else` plumbing—turning the domain model itself into an un-bypassable mathematical referee.

---
