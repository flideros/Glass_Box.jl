# Phase 2: Structural Fill Architecture (`Abstract Algebras & Higher-Order Constructions`)

![Source File Layout & Module Dependency Map](diagrams/module_dependency_map.png)

![Five-Layer Concentric Kernel & F-Algebra Architecture](docs/diagrams/axiom_dependency_graph.png)

**Phase 2: Structural Fill** places engineered structural layers—law-checked algebraic structures, order and quotient constructions, discrete intervals, multisets, categories, and boundary gluing rules—directly over the graded **Phase 1 Subgrade** (`CivicSet`, `CivicFiber`, `FOL`, `Provenance`). Every object and algebraic structure must pass its `FOL.jl` spec before use, stay immutable and extensional under load, and log a causal provenance token for each operation.

---

## 1. Order, Equivalence & Quotient Constructions

Structures that organize elements of an `AbstractCivicSet` before introducing binary operations:

| Structure / Object | Mathematical Definition | Core Operations & `FOL` Laws |
| :--- | :--- | :--- |
| **`EquivalenceRelation{T}`** | Reflexive, symmetric, transitive relation $\sim$ on carrier $U$ | Verified at construction by `reflexive_formula`, `symmetric_formula`, `transitive_formula`; equivalence class lookup $[x]_\sim$ |
| **`QuotientSet{T}`** | $U / {\sim} = \{ [x]_\sim \mid x \in U \}$ (`AbstractCivicSet`) | Canonical projection $\pi : U \to U/{\sim}$, representative lift, well-definedness check for induced functions $\bar{f}([x]) = f(x)$ |
| **`PartitionSet{T}`** | Pairwise-disjoint, exhaustive cover $\bigsqcup_{i \in I} B_i = U$ (`BitCivicSet` or `FiniteCivicSet` blocks) | Mutual exclusivity & cover `FOL` laws; `block_of(P, x)`, `move_element(P, x, from, to)` (atomic difference + union), `refine(P₁, P₂)` (meet), `coarsen(P₁, P₂)` (join) |
| **`Poset{T}` & `Lattice{T}`** | Partially ordered set $(U, \preceq)$ with meet ($\wedge$) and join ($\vee$) | `reflexive`, `antisymmetric`, `transitive` laws; `is_comparable`, `min_elements`, `max_elements`, `join(L, a, b)`, `meet(L, a, b)`, `BoundedLattice` ($\bot, \top$) |

---

## 2. Discrete Topology, Intervals & Multisets (`Bags`)

Higher-order set constructions for time windows, schedules, inventory counts, and boundary gluing:

![Generic Type Hierarchy (AbstractCivicBag{T, M} & AbstractCivicSet{T})](diagrams/civicset_type_hierarchy.png)

| Structure / Object | Mathematical Definition | Core Operations & `FOL` Laws |
| :--- | :--- | :--- |
| **`HalfOpenInterval{T}`** | $[s, e) = \{ x \in T \mid s \le x < e \}$ over totally ordered $(T, \le)$ | `isempty`, `length` / `measure`, `in`, `intersect` ($`[s_1, e_1) \cap [s_2, e_2)`$), `split_at(I, m)` ($`[s, m) \sqcup [m, e)`$), `coalesce`, and all **13 Allen Interval Relations** (`before`, `meets`, `overlaps`, `during`, `starts`, `finishes`, `equals`, plus converses) |
| **`IntervalSet{T}`** | Canonical sorted union of disjoint, non-adjacent `HalfOpenInterval{T}`s | Closed under `union`, `intersect`, `setdiff`, `complement` within horizon $H = [t_{\min}, t_{\max})$ |
| **`CivicBag{T, M}`** *(Multiset)* | Support `FiniteCivicSet{T}` + external `BagMultiplicityFiber{T, M}` ($m : T \to M$, zero-evicting; `<: AbstractCivicBag{T, M}`) | Multiset `sum` ($`m_1 + m_2`$), `union` ($`\max(m_1, m_2)`$), `intersect` ($`\min(m_1, m_2)`$), `setdiff` ($`\max(0, m_1 - m_2)`$), scalar scaling ($`k \cdot B`$), `cardinality` ($`\sum m(x)`$), `is_subbag`, `bag_fold`, `max_kits`, and Petri-net `fire_transition` |
| **`PiecewiseSheaf{I, V}`** | Step function mapping `IntervalSet` slices to `PartitionSet` or `CivicFiber` values | Automatic boundary splitting at event timestamps, adjacent slice coalescing on extensional equality, and **sheaf gluing / intersection** ($`\bigcap_{I_k \subseteq W} F(I_k)`$) |

---

## 3. Classical Abstract Algebraic Hierarchy

Parameterized algebraic structures over a carrier `AbstractCivicSet{T}` where every axiom is an inspectable `FOL` formula verified on construction (or via `NullLedger` for large carriers):

| Algebraic Structure | Signature & Operations | `FOL` Axioms Enforced |
| :--- | :--- | :--- |
| **`Magma{T}`** | $(S, \cdot)$ | Closure: $\forall a, b \in S.\; (a \cdot b \in S)$ |
| **`Semigroup{T}`** | $(S, \cdot)$ | Closure + **Associativity**: $\forall a, b, c \in S.\; (a \cdot b) \cdot c = a \cdot (b \cdot c)$ |
| **`Monoid{T}`** | $(S, \cdot, e)$ | Semigroup + **Two-Sided Identity**: $\forall a \in S.\; (e \cdot a = a \land a \cdot e = a)$ |
| **`CommutativeMonoid{T}`** | $(S, \cdot, e)$ | Monoid + **Commutativity**: $\forall a, b \in S.\; a \cdot b = b \cdot a$ |
| **`Group{T}`** | $(S, \cdot, e, {}^{-1})$ | Monoid + **Two-Sided Inverse**: $\forall a \in S.\; (a \cdot a^{-1} = e \land a^{-1} \cdot a = e)$ |
| **`AbelianGroup{T}`** | $(S, +, 0, -)$ | Commutative Monoid + Additive Inverse |
| **`Semiring{T}`** | $(S, +, \cdot, 0, 1)$ | $(S, +, 0)$ Commutative Monoid, $(S, \cdot, 1)$ Monoid, left/right **Distributivity**, and **Annihilation** ($0 \cdot a = a \cdot 0 = 0$) *(supports Phase 3 provenance polynomials)* |
| **`Ring{T}` & `CommutativeRing{T}`** | $(S, +, \cdot, 0, 1, -)$ | $(S, +, 0, -)$ Abelian Group + $(S, \cdot, 1)$ Monoid + Distributivity |
| **`Field{T}`** | $(S, +, \cdot, 0, 1, -, {}^{-1})$ | Commutative Ring where $(S \setminus \{0\}, \cdot, 1, {}^{-1})$ is an Abelian Group |

---

## 4. Categories & Functors

Lightweight multi-sorted composition generalizing single-sorted monoids to typed arrows and structure-preserving mappings:

| Categorical Construct | Mathematical Definition | Core Operations & `FOL` Laws |
| :--- | :--- | :--- |
| **`FiniteCategory{O, M}`** | Objects $\mathrm{Ob}(\mathcal{C})$, typed morphisms $f : A \to B$, and partial composition $g \circ f$ | Domain/codomain match ($`\mathrm{cod}(f) = \mathrm{dom}(g)`$), left/right identity ($`\mathrm{id}_B \circ f = f = f \circ \mathrm{id}_A`$), and associativity ($`(h \circ g) \circ f = h \circ (g \circ f)`$) verified via `FOL` |
| **`Functor{C, D}`** | Structure-preserving map $F : \mathcal{C} \to \mathcal{D}$ on objects and arrows | Preserves identities ($`F(\mathrm{id}_A) = \mathrm{id}_{F(A)}`$) and composition ($`F(g \circ f) = F(g) \circ F(f)`$) |
| **`NaturalTransformation`** | Family of arrows $\eta_X : F(X) \to G(X)$ between functors $F, G : \mathcal{C} \to \mathcal{D}$ | Naturality square commutativity ($`\forall f : X \to Y.\; G(f) \circ \eta_X = \eta_Y \circ F(f)`$) verified via `FOL` |

---

## 5. Compositional Rules, Morphisms & Monoid Actions

How structures interact and transform states safely across boundaries:

| Compositional Construct | Mathematical Definition | Core Operations & `FOL` Laws |
| :--- | :--- | :--- |
| **`AlgebraHomomorphism`** | Structure-preserving map $\phi : A \to B$ | Verifies $\phi(x \cdot_A y) = \phi(x) \cdot_B \phi(y)$ and $\phi(e_A) = e_B$; classifies `Monomorphism` (injective), `Epimorphism` (surjective), `Isomorphism` (bijective) |
| **`MonoidAction` & `PartialMonoidAction`** | Action $\alpha : M \times X \to X$ (or partial $M \times X \rightharpoonup X$) | Identity ($`\alpha(e, x) = x`$), compatibility ($`\alpha(m_1 \cdot m_2, x) = \alpha(m_1, \alpha(m_2, x))`$), plus **definedness guard `FOL` preconditions** for partial transitions (`checkIn`, `placeOutOfOrder`) |
| **`ProductAlgebra` ($A \times B$) & `Coproduct` ($A \sqcup B$)** | Component-wise product and disjoint sum of structures | Preserves algebraic laws automatically (`Monoid × Monoid -> Monoid`, `Ring × Ring -> Ring`) |
| **`Pullback` ($A \times_C B$) & `Pushout`** | Fibered product along shared boundary projections $f : A \to C, g : B \to C$ | Enforces boundary matching ($`f(a) = g(b)`$) for multi-property portfolio merges ($`\Sigma_A \oplus \Sigma_B`$) and temporal epoch gluing ($`\Sigma_{H_1} \otimes \Sigma_{H_2}`$) |

---

## Module Breakdown (`src/fill/`)

1. **`src/fill/Interval.jl` `[Live]`** — `HalfOpenInterval`, `IntervalSet`, `IntervalBox`, and all 13 Allen Interval Relations.
2. **`src/fill/Bags.jl` `[Live]`** — `AbstractCivicBag{T, M}`, `CivicBag{T, M}` semiring-valued multiset algebra (`+`, `∪`, `∩`, `setdiff`, `is_subbag`, `max_kits`), `BagMultiplicityFiber`, and Petri-net `fire_transition`.
3. **`src/fill/OrderAndQuotient.jl`** — `EquivalenceRelation`, `QuotientSet`, `PartitionSet`, `Poset`, and `Lattice`.
4. **`src/fill/Algebra.jl`** — `Magma`, `Semigroup`, `Monoid`, `CommutativeMonoid`, `Group`, `AbelianGroup`, `Semiring`, `Ring`, `Field`, `AlgebraHomomorphism`, `ProductAlgebra`, and `QuotientAlgebra`.
5. **`src/fill/Categories.jl`** — `FiniteCategory`, `Functor`, and `NaturalTransformation`.
6. **`src/fill/Composition.jl`** — `MonoidAction`, `PartialMonoidAction`, `PiecewiseSheaf`, and `Pullback` / `Pushout` boundary gluing.

