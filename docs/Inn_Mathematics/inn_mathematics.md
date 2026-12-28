# Inn Domain Mathematical Specification

## Tier 1: Subgrade Base Spaces, Temporal Horizon & Local Fibers

* **Temporal Horizon & Half-Open Interval Algebra (`Allen, 1983`):** Let $(T, \le)$ be a discrete totally ordered timeline bounded by $H = [t_{\min}, t_{\max})$. It generates the algebra of half-open intervals:

$$
\mathcal{I}_H = \{ [s, e) \subset T \mid t_{\min} \le s < e \le t_{\max} \}
$$

* **Pairwise-Disjoint Base Universes & Attached Local Fibers (`Halmos, 1960`):** Each local fiber equips its base universe directly ($\pi : E \to B$). Geometrically bounded local bundles (such as fixtures inside a single room) operate as open-ended finite sets, while expandable epoch-indexed carrier universes ($U_R, U_G, U_S$) map onto dense index structures:

  * **Stratified Amenity Universe ($U_{\mathrm{amen}}$):** Partitioned into fixed structural room amenities and purchasable add-ons / direct hotel offerings:

    $$
    U_{\mathrm{amen}} = U_{\mathrm{amen}}^{\mathrm{fixed}} \sqcup U_{\mathrm{amen}}^{\mathrm{purch}}
    $$

    * $U_{\mathrm{amen}}^{\mathrm{fixed}}$: Permanent room fixtures (`Beds`, `Bath`, `Kitchen`, `Access`, `Tech`) equipping `RoomType`.
    * $U_{\mathrm{amen}}^{\mathrm{purch}}$: Purchasable room add-ons (e.g., `:RollawayBed`, `:Crib`, `:PetFee`) and standalone hotel offerings (e.g., `:SpaPass`, `:ParkingPass`, `:BreakfastVoucher`).

  * **Room Base Space ($U_R$, unit `:Rooms`) & Local Fibers:**

    * **RoomType Product ($\kappa : U_R \to \mathrm{RoomType}$):** Each room type $\tau$ is a Cartesian product of finite subsets drawn from $U_{\mathrm{amen}}^{\mathrm{fixed}}$:

      $$
      \tau = (\mathrm{Beds}_\tau, \mathrm{Bath}_\tau, \mathrm{Kitchen}_\tau, \mathrm{Access}_\tau, \mathrm{Tech}_\tau)
      $$

      * **Derived Sleeping Capacity:** $\mathrm{sleep\_cap}(r) = \sum_{b \in \mathrm{Beds}_{\kappa(r)}} \mathrm{cap}(\mathrm{kind}(b))$
      * **Derived Bed Breakdown:** $\mathrm{beds}(r) = \{ k \mapsto \lvert \{b \in \mathrm{Beds}_{\kappa(r)} \mid \mathrm{kind}(b) = k\} \rvert \}$

    * **Room Operational Fiber ($\sigma : U_R \to S_{\mathrm{room}}$):** Maps every room to its physical readiness state:

      $$
      S_{\mathrm{room}} = \{ \mathrm{:Ready}, \mathrm{:CheckedIn}, \mathrm{:DueOut}, \mathrm{:Dirty} \}
      $$

  * **Guest Base Space ($U_G$, unit `:Guests`):** Finite set of guest / occupant slots paired bijectively with occupied rooms.

  * **Staff Base Space ($U_S$, unit `:Staff` — zero PII) & Local Fiber:**
    * **Role Fiber ($\rho : U_S \to S_{\mathrm{role}}$):** $S_{\mathrm{role}} = \{ \mathrm{:FrontDesk}, \mathrm{:Housekeeping}, \mathrm{:Maintenance}, \mathrm{:Training} \}$
    * **Authorization Fiber ($\mathrm{auth} : U_S \to \mathcal{P}(S_{\mathrm{auth}})$):** $S_{\mathrm{auth}} = \{ \mathrm{:CheckInGuest}, \mathrm{:MarkRoomReady}, \mathrm{:PlaceOutOfOrder}, \mathrm{:OverrideBilling} \}$
    * **Budgetary Role Rate ($w : S_{\mathrm{role}} \to \mathbb{R}_{\ge 0}$):** Standard hourly rate per role.

---

## Tier 2: Temporal Partitions, Pricing & Stratified Transactions (`Interval × PartitionSet`)

* **PricingUniverse Product Partition ($\mathcal{P}_{\mathrm{price}}$ — Federated Universe $\Sigma_{\mathrm{price}}$):** Operates over the shared timeline $H$ as a piecewise-constant partition over room subsets and amenity bundles $\Omega_{\mathrm{price}} \subseteq \mathcal{P}(U_R) \times \mathcal{P}(U_{\mathrm{amen}})$, equipped with valuation functional $\pi_{\mathrm{rate}} : \Omega_{\mathrm{price}} \times \mathcal{I}_H \to \mathbb{R}_{\ge 0}$:

$$
\forall t \in H,\quad C_1(t) \sqcup C_2(t) \sqcup \cdots \sqcup C_m(t) = \Omega_{\mathrm{price}}(t)
$$

  * **Room-Bound Pricing ($R_j \neq \emptyset$):** Prices room subsets $R_j \subseteq U_R$ bundled with fixed or purchasable amenities $M_j \subseteq U_{\mathrm{amen}}$.
  * **Direct Hotel Sales Pricing ($R_j = \emptyset$):** Prices standalone purchasable amenities $(\emptyset, M_j)$ with $M_j \subseteq U_{\mathrm{amen}}^{\mathrm{purch}}$ across $I_k$.

* **RoomPartition ($\mathcal{P}_R : H \to \mathrm{Part}_3(U_R)$):** Piecewise-constant step function (`Mac Lane & Moerdijk, 1992`) mapping elementary slices $I_k \subset H$ to $(A(t), B(t), O(t))$ (`Available`, `Booked`, `OutOfOrder`):

$$
\forall t \in H,\quad A(t) \sqcup B(t) \sqcup O(t) = U_R
$$

  * **Initial Commissioning Boundary Condition ($t_{\min}$):** Every newly onboarded or constructed room initializes out of service in `:Dirty` readiness state, requiring an explicit commissioning transition before entering sellable inventory:

    $$
    O(t_{\min}) = U_R,\quad A(t_{\min}) = \emptyset,\quad B(t_{\min}) = \emptyset,\quad \forall r \in U_R,\; \sigma_{t_{\min}}(r) = \mathrm{:Dirty}
    $$

  * **Sellable Capacity at $t$:**

    $$
    \lvert U_R \setminus O(t) \rvert = \lvert A(t) \rvert + \lvert B(t) \rvert
    $$

  * **Continuous Availability over $[s, e)$:**

    $$
    \bigcap_{I_k \subseteq [s, e)} A(I_k)
    $$

* **GuestPartition ($\mathcal{P}_G : H \to \mathrm{Part}_4(U_G)$):**

$$
\forall t \in H,\quad G_{\mathrm{free}}(t) \sqcup G_{\mathrm{res}}(t) \sqcup G_{\mathrm{in}}(t) \sqcup G_{\mathrm{disp}}(t) = U_G
$$

* **StaffPartition ($\mathcal{P}_S : H \to \mathrm{Part}_3(U_S)$):**

$$
\forall t \in H,\quad S_{\mathrm{on}}(t) \sqcup S_{\mathrm{off}}(t) \sqcup S_{\mathrm{vac}}(t) = U_S
$$

  * **Operational Labor Cost over $[T_1, T_2)$:**

    $$
    \mathrm{Cost}_{\mathrm{ops}}([T_1, T_2)) = \sum_{I_k \subseteq [T_1, T_2)} (e_k - s_k) \sum_{e \in S_{\mathrm{on}}(I_k)} w(\rho(e))
    $$

* **Stratified TransactionSet ($\mathcal{T}$):** Separates discrete financial, ancillary, and asset events from continuous temporal slices:

$$
\mathcal{T} = T_{\mathrm{bookings}} \sqcup T_{\mathrm{ancillary}} \sqcup T_{\mathrm{maintenance}} \sqcup T_{\mathrm{purchases}} \sqcup T_{\mathrm{payroll}}
$$

---

## Tier 3: Composite Inn Aggregate ($\Sigma$), Sheaf Overlay & Portfolio Pullback ($\Sigma_1 \oplus \Sigma_2$)

The Inn Aggregate $\Sigma$ binds Tiers 1 and 2 via a bijective stay assignment $\alpha \subset U_G \times \mathcal{I}_H \times U_R$ and nine First-Order Logic coupling implications (`Eilenberg, 1974`):

* **Room–Guest Conservation:**

$$
\forall t \in H,\quad \lvert B(t) \rvert = \lvert G_{\mathrm{res}}(t) \rvert + \lvert G_{\mathrm{in}}(t) \rvert
$$

* **Commercial Hold Implication:**

$$
\forall t \in H,\quad B(t) = \bigcup_{\mathrm{tx} \in T_{\mathrm{bookings}}^{\mathrm{active}}(t)} \mathrm{tx}.S_{\mathrm{rooms}}
$$

* **No Double-Booking:**

$$
\forall (g_1, W_1, r_1), (g_2, W_2, r_2) \in \alpha,\quad (r_1 = r_2 \land W_1 \cap W_2 \neq \emptyset) \implies g_1 = g_2
$$

* **Check-In & Commissioning Readiness Gates:**

$$
\mathrm{check\_in}(g, r, e, t) \implies r \in B(t) \land g \in G_{\mathrm{res}}(t) \land \sigma(r) = \mathrm{:Ready}
$$

$$
\mathrm{commission\_room}(r, e, t) \implies r \in O(t) \land \sigma(r) = \mathrm{:Dirty} \land \mathrm{:MarkRoomReady} \in \mathrm{auth}(e) \land \sigma'(r) = \mathrm{:Ready} \land r \in A'(t)
$$

* **Maintenance Safety & Dirty Postcondition:**

$$
\forall r \in U_R,\quad r \in O(t) \implies \sigma(r) \notin \{ \mathrm{:CheckedIn}, \mathrm{:DueOut} \}
$$

$$
\mathrm{place\_out\_of\_order}(r, W) \implies \sigma'(r) = \mathrm{:Dirty}
$$

* **Staff Authorization Gate:**

$$
\mathrm{exec}(a, e, t) \implies e \in S_{\mathrm{on}}(t) \land c_a \in \mathrm{auth}(e)
$$

* **Trainee Supervision Implication ($\rho(e) = \mathrm{:Training}$):**

$$
\rho(e) = \mathrm{:Training} \implies \left(\mathrm{exec}(a, e, m, t) \iff e, m \in S_{\mathrm{on}}(t) \land c_a \in \mathrm{auth}(m)\right)
$$

* **Pricing Amenity Coverage Implication ($\Sigma_{\mathrm{price}}$):** A room $r$ only qualifies for a room-bound pricing cell $(R_j, M_j)$ if it belongs to $R_j$ and its fixed room amenities plus any purchased add-ons cover $M_j$:

$$
(r, M_j) \in \Omega_{\mathrm{price}} \land R_j \neq \emptyset \implies r \in R_j \land M_j \subseteq \left(\mathrm{Amenities}_{\kappa(r)} \cup M_{\mathrm{purch}}(r)\right)
$$

* **Unique Room-Bound Ancillary Transaction Implication ($T_{\mathrm{ancillary}}$):** An ancillary purchase tied to room $r$ across window $W$ implies a unique active guest stay in $\alpha$ (whereas standalone hotel sales carry $\mathrm{room\_opt} = \emptyset$):

$$
\mathrm{tx} \in T_{\mathrm{ancillary}} \land \mathrm{tx}.\mathrm{room\_opt} = \{r\} \implies \exists!\, g \in U_G,\; (g, W, r) \in \alpha
$$

* **Sheaf Overlay & Spatio-Temporal Monoids ($\oplus$ and $\otimes$):**

  * **Yield & Discount Leakage Overlay:** Overlaying $\mathcal{P}_{\mathrm{price}}$ onto $B(t)$ across $[T_1, T_2)$ evaluates theoretical rack value against actual settled cash in $T_{\mathrm{bookings}} \sqcup T_{\mathrm{ancillary}}$ without polluting operational state.

  * **Spatial Portfolio Pullback ($\Sigma_A \oplus \Sigma_B$):** Merges disjoint properties ($U_{R,A} \cap U_{R,B} = \emptyset$) across matching horizons into one `RegionalHospitalityGroup` object.

  * **Temporal Epoch Gluing ($\Sigma_{H_1} \otimes \Sigma_{H_2}$):** Partitions multi-year operation into bounded fiscal epochs ($H_{\mathrm{total}} = H_1 \sqcup H_2 \sqcup \cdots \sqcup H_n$, keeping at most a trailing year in live RAM) and glues adjacent epochs $\Sigma_1 = \mathrm{Inn}([t_1, t_2))$ and $\Sigma_2 = \mathrm{Inn}([t_2, t_3))$ whenever their boundary states match at the seam $t_2$:

    $$
    \mathrm{BoundaryMatch}(\Sigma_1, \Sigma_2, t_2) \iff \lim_{t \to t_2^-} \mathcal{P}_R^{(1)}(t) = \mathcal{P}_R^{(2)}(t_2) \land \sigma^{(1)}(t_2^-) = \sigma^{(2)}(t_2)
    $$

    *(Non-contiguous epochs—such as comparing Q4 across three separate years—gather via direct sum $\bigoplus_{k \in S} \Sigma_{H_k}$ for multi-period `cata` analytics.)*

  * *Epoch Closure Rule:* Every transaction interval obeys $W_{\text{stay}} \subseteq H_k$; stays crossing an epoch seam $t_{\text{seam}}$ partition at purchase time into contiguous epoch-local transactions ($[s, t_{\text{seam}})$ in $H_1$ and $[t_{\text{seam}}, e)$ in $H_2$), aggregated on the guest receipt.
      
