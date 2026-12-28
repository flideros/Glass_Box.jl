# Inn Domain Mathematical Specification

## Tier 1: Subgrade Base Spaces, Temporal Horizon & Local Fibers

1. **Temporal Horizon & Half-Open Interval Algebra (`Allen, 1983`):**
   Let $(T, \le)$ be a discrete totally ordered timeline bounded by $H = [t_{\min}, t_{\max})$. It generates the algebra of half-open intervals:

   $$\mathcal{I}_H = \bigl\{ [s, e) \subset T \;\big\vert{}\; t_{\min} \le s < e \le t_{\max} \bigr\}$$

2. **Pairwise-Disjoint Base Universes & Attached Local Fibers (`Halmos, 1960`):**
   Each local fiber equips its base universe directly ($\pi : E \to B$). Geometrically bounded local bundles (such as fixtures inside a single room) operate as open-ended finite sets, while expandable epoch-indexed carrier universes ($U_R, U_G, U_S$) map onto dense index structures:

   * **Stratified Amenity Universe ($U_{\text{amen}}$):**
     Partitioned into fixed structural room amenities and purchasable add-ons / direct hotel offerings:

     $$U_{\text{amen}} = U_{\text{amen}}^{\text{fixed}} \sqcup U_{\text{amen}}^{\text{purch}}$$

     * $U_{\text{amen}}^{\text{fixed}}$: Permanent room fixtures (`Beds`, `Bath`, `Kitchen`, `Access`, `Tech`) equipping `RoomType`.
     * $U_{\text{amen}}^{\text{purch}}$: Purchasable room add-ons (e.g., `:RollawayBed`, `:Crib`, `:PetFee`) and standalone hotel offerings (e.g., `:SpaPass`, `:ParkingPass`, `:BreakfastVoucher`).

   * **Room Base Space ($U_R$, unit `:Rooms`) & Local Fibers:**
     * **`RoomType` Product ($\kappa : U_R \to \text{RoomType}$):** Each room type $\tau$ is a Cartesian product of finite subsets drawn from $U_{\text{amen}}^{\text{fixed}}$:

       $$\tau = \bigl(\text{Beds}_\tau,\; \text{Bath}_\tau,\; \text{Kitchen}_\tau,\; \text{Access}_\tau,\; \text{Tech}_\tau\bigr)$$

       * *Derived Sleeping Capacity:* $\text{sleep\_cap}(r) = \sum_{b \in \text{Beds}_{\kappa(r)}} \text{cap}\bigl(\text{kind}(b)\bigr)$
       * *Derived Bed Breakdown:* $\text{beds}(r) = \bigl\{ k \mapsto \lvert \{b \in \text{Beds}_{\kappa(r)} \mid \text{kind}(b) = k\} \rvert \bigr\}$

     * **Room Operational Fiber ($\sigma : U_R \to S_{\text{room}}$):** Maps every room to its physical readiness state:

       $$S_{\text{room}} = \{\text{:Ready},\; \text{:CheckedIn},\; \text{:DueOut},\; \text{:Dirty}\}$$

   * **Guest Base Space ($U_G$, unit `:Guests`):**
     Finite set of guest / occupant slots paired bijectively with occupied rooms.

   * **Staff Base Space ($U_S$, unit `:Staff` — zero PII) & Local Fiber:**
     * **Role Fiber ($\rho : U_S \to S_{\text{role}}$):** $S_{\text{role}} = \{\text{:FrontDesk},\; \text{:Housekeeping},\; \text{:Maintenance},\; \text{:Training}\}$
     * **Authorization Fiber ($\text{auth} : U_S \to \mathcal{P}(S_{\text{auth}})$):** $S_{\text{auth}} = \{\text{:CheckInGuest},\; \text{:MarkRoomReady},\; \text{:PlaceOutOfOrder},\; \text{:OverrideBilling}\}$
     * **Budgetary Role Rate ($w : S_{\text{role}} \to \mathbb{R}_{\ge 0}$):** Standard hourly rate per role.

---

## Tier 2: Temporal Partitions, Pricing & Stratified Transactions (`Interval × PartitionSet`)

1. **`PricingUniverse` Product Partition ($\mathcal{P}_{\text{price}}$ — Federated Universe $\Sigma_{\text{price}}$):**
   Operates over the shared timeline $H$ as a piecewise-constant partition over room subsets and amenity bundles $\Omega_{\text{price}} \subseteq \mathcal{P}(U_R) \times \mathcal{P}(U_{\text{amen}})$, equipped with valuation functional $\pi_{\text{rate}} : \Omega_{\text{price}} \times \mathcal{I}_H \to \mathbb{R}_{\ge 0}$:

   $$\forall t \in H,\quad C_1(t) \sqcup C_2(t) \sqcup \dots \sqcup C_m(t) = \Omega_{\text{price}}(t)$$

   * *Room-Bound Pricing ($R_j \neq \emptyset$):* Prices room subsets $R_j \subseteq U_R$ bundled with fixed or purchasable amenities $M_j \subseteq U_{\text{amen}}$.
   * *Direct Hotel Sales Pricing ($R_j = \emptyset$):* Prices standalone purchasable amenities $(\emptyset, M_j)$ with $M_j \subseteq U_{\text{amen}}^{\text{purch}}$ across $I_k$.

2. **`RoomPartition` ($\mathcal{P}_R : H \to \text{Part}_3(U_R)$):**
   Piecewise-constant step function (`Mac Lane & Moerdijk, 1992`) mapping elementary slices $I_k \subset H$ to $(A(t), B(t), O(t))$ (*Available*, *Booked*, *OutOfOrder*):

   $$\forall t \in H,\quad A(t) \sqcup B(t) \sqcup O(t) = U_R$$

   * **Initial Commissioning Boundary Condition ($t_{\min}$):**
     Every newly onboarded or constructed room initializes out of service in `:Dirty` readiness state, requiring an explicit commissioning transition before entering sellable inventory:

     $$O(t_{\min}) = U_R, \quad A(t_{\min}) = \emptyset, \quad B(t_{\min}) = \emptyset, \quad \forall r \in U_R,\; \sigma_{t_{\min}}(r) = \text{:Dirty}$$

   * **Sellable Capacity at $t$:**

     $$\lvert U_R \setminus O(t) \rvert = \lvert A(t) \rvert + \lvert B(t) \rvert$$

   * **Continuous Availability over $[s, e)$:**

     $$\bigcap_{I_k \subseteq [s, e)} A(I_k)$$

3. **`GuestPartition` ($\mathcal{P}_G : H \to \text{Part}_4(U_G)$):**

   $$\forall t \in H,\quad G_{\text{free}}(t) \sqcup G_{\text{res}}(t) \sqcup G_{\text{in}}(t) \sqcup G_{\text{disp}}(t) = U_G$$

4. **`StaffPartition` ($\mathcal{P}_S : H \to \text{Part}_3(U_S)$):**

   $$\forall t \in H,\quad S_{\text{on}}(t) \sqcup S_{\text{off}}(t) \sqcup S_{\text{vac}}(t) = U_S$$

   * **Operational Labor Cost over $[T_1, T_2)$:**

     $$\text{Cost}_{\text{ops}}([T_1, T_2)) = \sum_{I_k \subseteq [T_1, T_2)} (e_k - s_k) \sum_{e \in S_{\text{on}}(I_k)} w\bigl(\rho(e)\bigr)$$

5. **Stratified `TransactionSet` ($\mathcal{T}$):**
   Separates discrete financial, ancillary, and asset events from continuous temporal slices:

   $$\mathcal{T} = T_{\text{bookings}} \sqcup T_{\text{ancillary}} \sqcup T_{\text{maintenance}} \sqcup T_{\text{purchases}} \sqcup T_{\text{payroll}}$$

---

## Tier 3: Composite `Inn` Aggregate ($\Sigma$), Sheaf Overlay & Portfolio Pullback ($\Sigma_1 \oplus \Sigma_2$)

The `Inn` Aggregate $\Sigma$ binds Tiers 1 and 2 via a bijective stay assignment $\alpha \subset U_G \times \mathcal{I}_H \times U_R$ and **nine First-Order Logic coupling implications** (`Eilenberg, 1974`):

1. **Room–Guest Conservation:**

   $$\forall t \in H,\quad \lvert B(t) \rvert = \lvert G_{\text{res}}(t) \rvert + \lvert G_{\text{in}}(t) \rvert$$

2. **Commercial Hold Implication:**

   $$\forall t \in H,\quad B(t) = \bigcup_{\text{tx} \in T_{\text{bookings}}^{\text{active}}(t)} \text{tx}.S_{\text{rooms}}$$

3. **No Double-Booking:**

   $$\forall (g_1, W_1, r_1), (g_2, W_2, r_2) \in \alpha,\quad \bigl(r_1 = r_2 \land W_1 \cap W_2 \neq \emptyset\bigr) \implies g_1 = g_2$$

4. **Check-In & Commissioning Readiness Gates:**

   $$\text{check\_in}(g, r, e, t) \implies r \in B(t) \;\land\; g \in G_{\text{res}}(t) \;\land\; \sigma(r) = \text{:Ready}$$

   $$\text{commission\_room}(r, e, t) \implies r \in O(t) \;\land\; \sigma(r) = \text{:Dirty} \;\land\; \text{:MarkRoomReady} \in \text{auth}(e) \;\land\; \sigma'(r) = \text{:Ready} \;\land\; r \in A'(t)$$

5. **Maintenance Safety & Dirty Postcondition:**

   $$\forall r \in U_R,\quad r \in O(t) \implies \sigma(r) \notin \{\text{:CheckedIn},\; \text{:DueOut}\}$$

   $$\text{place\_out\_of\_order}(r, W) \implies \sigma'(r) = \text{:Dirty}$$

6. **Staff Authorization Gate:**

   $$\text{exec}(a, e, t) \implies e \in S_{\text{on}}(t) \;\land\; c_a \in \text{auth}(e)$$

7. **Trainee Supervision Implication ($\rho(e) = \text{:Training}$):**

   $$\rho(e) = \mathrm{Training} \implies \bigl(\mathrm{exec}(a, e, m, t) \iff e, m \in S_{\mathrm{on}}(t) \;\land\; c_a \in \mathrm{auth}(m)\bigr)$$

8. **Pricing Amenity Coverage Implication ($\Sigma_{\text{price}}$):**
   A room $r$ only qualifies for a room-bound pricing cell $(R_j, M_j)$ if it belongs to $R_j$ and its fixed room amenities plus any purchased add-ons cover $M_j$:

   $$(r, M_j) \in \Omega_{\text{price}} \;\land\; R_j \neq \emptyset \implies r \in R_j \;\land\; M_j \subseteq \bigl(\text{Amenities}_{\kappa(r)} \cup M_{\text{purch}}(r)\bigr)$$

9. **Unique Room-Bound Ancillary Transaction Implication ($T_{\text{ancillary}}$):**
   An ancillary purchase tied to room $r$ across window $W$ implies **a unique** active guest stay in $\alpha$ (whereas standalone hotel sales carry $\text{room\_opt} = \emptyset$):

   $$\text{tx} \in T_{\text{ancillary}} \;\land\; \text{tx.room\_opt} = \{r\} \implies \exists!\, g \in U_G,\; (g, W, r) \in \alpha$$

10. **Sheaf Overlay & Spatio-Temporal Monoids ($\oplus$ and $\otimes$):**
    * **Yield & Discount Leakage Overlay:** Overlaying $\mathcal{P}_{\text{price}}$ onto $B(t)$ across $[T_1, T_2)$ evaluates theoretical rack value against actual settled cash in $T_{\text{bookings}} \sqcup T_{\text{ancillary}}$ without polluting operational state.
    * **Spatial Portfolio Pullback ($\Sigma_A \oplus \Sigma_B$):** Merges disjoint properties ($U_{R,A} \cap U_{R,B} = \emptyset$) across matching horizons into one `RegionalHospitalityGroup` object.
    * **Temporal Epoch Gluing ($\Sigma_{H_1} \otimes \Sigma_{H_2}$):** Partitions multi-year operation into bounded fiscal epochs ($H_{\text{total}} = H_1 \sqcup H_2 \sqcup \dots \sqcup H_n$, keeping at most a trailing year in live RAM) and glues adjacent epochs $\Sigma_1 = \text{Inn}([t_1, t_2))$ and $\Sigma_2 = \text{Inn}([t_2, t_3))$ whenever their boundary states match at the seam $t_2$:

      $$\text{BoundaryMatch}(\Sigma_1, \Sigma_2, t_2) \iff \lim_{t \to t_2^-} \mathcal{P}_R^{(1)}(t) = \mathcal{P}_R^{(2)}(t_2) \;\land\; \sigma^{(1)}(t_2^-) = \sigma^{(2)}(t_2)$$

      *(Non-contiguous epochs—such as comparing Q4 across three separate years—gather via direct sum $\bigoplus_{k \in S} \Sigma_{H_k}$ for multi-period `cata` analytics.)*

      * *Epoch Closure Rule:* Every transaction interval obeys $W_{\text{stay}} \subseteq H_k$; stays crossing an epoch seam $t_{\text{seam}}$ partition at purchase time into contiguous epoch-local transactions ($[s, t_{\text{seam}})$ in $H_1$ and $[t_{\text{seam}}, e)$ in $H_2$), aggregated on the guest receipt.
      
