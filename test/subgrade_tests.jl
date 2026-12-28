# ==============================================================================
# Glass_Box — Phase 1: Subgrade Verification Suite
# Covers: Provenance.jl, CivicSet.jl, CivicFiber.jl, FOL.jl & End-to-End Wiring
# ==============================================================================

@testset "Phase 1: Subgrade" begin

    # --------------------------------------------------------------------------
    # 1. Provenance.jl — Causal DAG, Three-Track Railroad & NDJSON Durability
    # --------------------------------------------------------------------------
    @testset "Provenance & Three-Track Railroad" begin
        fixed_clock = () -> DateTime(2026, 12, 22, 18, 0, 0)
        io_buf = IOBuffer()
        ledger = ActiveLedger(:Epoch_Test; clock = fixed_clock, io = io_buf)

        # Root claims (Step 1)
        t1 = record!(ledger; source=:BoundaryGate, operation=:init_a, signage="A ⊆ U", note="Root A")
        t2 = record!(ledger; source=:BoundaryGate, operation=:init_b, signage="B ⊆ U", note="Root B")
        @test t1 == UInt64(1)
        @test t2 == UInt64(2)
        @test ledger.tokens[t1].step == 1

        # Derived step (Step 2 = 1 + max(1, 1))
        t3 = record!(ledger; source=:CivicSet, operation=:intersect, status=:Warning,
                     parents=[t1, t2], signage="A ∩ B", note="Low reserve warning")
        @test ledger.tokens[t3].step == 2
        @test verify_dag(ledger) == true

        # Root sources extraction (Step == 1) & status filtering
        roots = root_sources(ledger, t3)
        @test length(roots) == 2
        @test Set(r.id for r in roots) == Set([UInt64(1), UInt64(2)])
        @test length(tokens_by_status(ledger, :Warning)) == 1
        @test occursin("Low reserve warning", lineage_trail(ledger, t3))

        # Streaming NDJSON sink vs export_ndjson parity
        streamed_lines = split(chomp(String(take!(io_buf))), "\n")
        @test length(streamed_lines) == 3
        @test JSON.parse(streamed_lines[3])["step"] == 2

        # Three-Track Railroad: and_then & combine_results
        r_valid   = Valid(10, t1)
        r_warn    = Warning(20, [:SoftThreshold], "Margin thin", t2)
        r_violate = Violation(:HardStop, "Blocked", "x > 0", t3)

        merged_warn = combine_results(r_valid, r_warn) do a, b, parents
            Valid(a + b, t3)
        end
        @test merged_warn isa Warning{Int}
        @test merged_warn.value == 30
        @test merged_warn.warnings == [:SoftThreshold]

        halted = and_then(merged_warn) do val, pid
            # Parallel Violation + Violation merge returns first Violation cleanly without ambiguity
            r_violate2 = Violation(:SecondStop, "Blocked 2", "y > 0", t3)
            both_bad = combine_results((a, b, parents) -> Valid(a + b, t3), r_violate, r_violate2)
            @test both_bad isa Violation
            @test both_bad.code == :HardStop
            return r_violate
        end
        @test halted isa Violation
        @test halted.code == :HardStop

        # NullLedger zero-allocation fast path
        null_led = NullLedger()
        record!(null_led; source=:Test, operation=:noop)
        @test (@allocated record!(null_led; source=:Test, operation=:noop)) == 0
    end

    # --------------------------------------------------------------------------
    # 2. CivicSet.jl — Holy Traits & Complete ZFC Set Combinators
    # --------------------------------------------------------------------------
    @testset "CivicSet & ZFC Operations" begin
        led = NullLedger()
        U = collect(1:100)
        A = BitCivicSet(U, collect(1:40))
        B = BitCivicSet(U, collect(41:70))
        C = BitCivicSet(U, collect(1:20))

        # Traits & Cardinality
        @test IsFinite(typeof(A)) isa FiniteTrait
        @test IsCountable(typeof(A)) isa CountableTrait
        @test civic_cardinality(A) == 40
        @test civic_isempty(A) == false
        @test civic_isempty(FiniteCivicSet{Int}()) == true

        # Relations: ⊆, ⊂, ==, isdisjoint
        @test civic_issubset(C, A) == true
        @test civic_ispropersubset(C, A) == true
        @test civic_ispropersubset(A, A) == false
        @test civic_isdisjoint(A, B) == true
        @test civic_equal(A, BitCivicSet(U, collect(1:40))) == true

        # Combinators: ∪, ∩, \, △, complement
        u_ab = civic_union(A, B; ledger=led).value
        @test civic_cardinality(u_ab) == 70
        @test civic_equal(civic_setdiff(u_ab, B; ledger=led).value, A) == true

        comp_ab = civic_complement(u_ab; ledger=led).value
        @test civic_cardinality(comp_ab) == 30
        @test 75 ∈ comp_ab

        # De Morgan's Law: (A ∪ B)ᶜ == Aᶜ ∩ Bᶜ
        comp_a = civic_complement(A; ledger=led).value
        comp_b = civic_complement(B; ledger=led).value
        @test civic_equal(comp_ab, civic_intersect(comp_a, comp_b; ledger=led).value) == true

        # Symmetric difference: A △ C == A \ C (since C ⊂ A)
        sym_ac = civic_symdiff(A, C; ledger=led).value
        @test civic_equal(sym_ac, civic_setdiff(A, C; ledger=led).value) == true

        # Higher constructions: ×, 𝒫(A) + explosion guard, image, preimage, filter
        small_x = FiniteCivicSet([1, 2])
        small_y = FiniteCivicSet([:a, :b])
        prod_xy = civic_product(small_x, small_y; ledger=led).value
        @test civic_cardinality(prod_xy) == 4
        @test (1, :b) ∈ prod_xy

        pset = civic_powerset(FiniteCivicSet([1, 2, 3]); ledger=led).value
        @test civic_cardinality(pset) == 8

        # Powerset safety cap violation
        too_big = civic_powerset(A; max_elements=10, ledger=led)
        @test too_big isa Violation
        @test too_big.code == :PowersetExplosionGuard

        # Direct image, pre-image & ZFC filter
        img = civic_image(x -> x % 3, FiniteCivicSet([1, 2, 3, 4, 5]); ledger=led).value
        @test civic_equal(img, FiniteCivicSet([0, 1, 2])) == true

        pre = civic_preimage(x -> x^2, FiniteCivicSet([1, 2, 3, 4]), FiniteCivicSet([4, 16]); ledger=led).value
        @test civic_equal(pre, FiniteCivicSet([2, 4])) == true

        filt = civic_filter(iseven, FiniteCivicSet([1, 2, 3, 4, 5, 6]); ledger=led).value
        @test civic_equal(filt, FiniteCivicSet([2, 4, 6])) == true

        # Infinite set traits & guards
        nat = InfiniteGeneratorSet{Int}(x -> x >= 1, "ℕ")
        @test IsFinite(typeof(nat)) isa InfiniteTrait
        @test IsCountable(typeof(nat)) isa CountableTrait
        @test civic_cardinality(nat) == :CountablyInfinite
        @test_throws ErrorException civic_issubset(nat, A)
    end

    # --------------------------------------------------------------------------
    # 3. CivicFiber.jl — External Projections & Algebraic Bundle Ops
    # --------------------------------------------------------------------------
    @testset "CivicFiber & Bundle Operations" begin
        led = NullLedger()
        U_R = [:R101, :R102, :R103]

        # ConstantFiber -> promote_indexed -> set_fiber (copy-on-write)
        σ0 = ConstantFiber{Symbol, Symbol}(:Dirty)
        @test σ0(:R101) == :Dirty

        σ1 = promote_indexed(σ0, U_R, :R101, :Ready; ledger=led).value
        @test σ1(:R101) == :Ready
        @test σ1(:R102) == :Dirty
        @test σ0(:R101) == :Dirty # Original fiber strictly unmutated

        σ2 = set_fiber(σ1, :R102, :Ready; ledger=led).value
        @test σ2(:R102) == :Ready

        # DictFiber with fallback & DerivedFiber
        notes = DictFiber(Dict(:R103 => :Maintenance), :None)
        @test notes(:R103) == :Maintenance
        @test notes(:R101) == :None

        κ = IndexedFiber(U_R, [:Single, :Double, :Suite])
        cap = DerivedFiber{Symbol, Int}(r -> κ(r) == :Suite ? 4 : 2)
        @test cap(:R103) == 4

        # Fiber combinators: compose_fibers, pair_fibers, restrict_fiber, where_fiber
        doubled_cap = compose_fibers(c -> 2c, cap, Int)
        @test doubled_cap(:R103) == 8

        paired = pair_fibers(κ, σ2)
        @test paired(:R101) == (:Single, :Ready)

        restricted = restrict_fiber(σ2, FiniteCivicSet([:R101, :R102]))
        @test restricted(:R101) == :Ready
        @test_throws DomainError restricted(:R103)

        ready_pred = where_fiber(σ2, ==(:Ready))
        @test (:R101 ∈ ready_pred) == true
        @test (:R103 ∈ ready_pred) == false
    end

    # --------------------------------------------------------------------------
    # 4. FOL.jl & Full End-to-End Subgrade Integration
    # --------------------------------------------------------------------------
    @testset "FOL AST, Quantifiers, Laws & End-to-End Wiring" begin
        # All derived connectives truth table over (T,T), (T,F), (F,T), (F,F)
        P = PredicateAtom(:p, VarTerm(:x))
        Q = PredicateAtom(:q, VarTerm(:x))
        envs = [(x=i, p = v -> v in (1, 2), q = v -> v in (1, 3)) for i in 1:4]

        @test [evaluate(iff(P, Q), e) for e in envs]  == [true, false, false, true]
        @test [evaluate(xor(P, Q), e) for e in envs]  == [false, true, true, false]
        @test [evaluate(nand(P, Q), e) for e in envs] == [false, true, true, true]
        @test [evaluate(nor(P, Q), e) for e in envs]  == [false, false, false, true]
        @test [evaluate(xnor(P, Q), e) for e in envs] == [true, false, false, true]

        # Canonical mapping & relational laws (bijection & transitivity)
        # Canonical mapping & relational laws (two-way bijection & transitivity)
        bij_fwd = bijective_formula(:f, :A, :B)
        bij_inv = bijective_formula(:f_inv, :B, :A)
        A_bij = FiniteCivicSet([1, 2]; label="A")
        B_bij = FiniteCivicSet([10, 20]; label="B")
        f_fwd = x -> 10x
        f_inv = y -> y ÷ 10

        @test evaluate(bij_fwd, (A = A_bij, B = B_bij, f = f_fwd)) == true
        @test evaluate(bij_inv, (A = A_bij, B = B_bij, f_inv = f_inv)) == true
        # Round-trip inverse identity in both directions: ∀x ∈ A.(f⁻¹(f(x)) = x) ∧ ∀y ∈ B.(f(f⁻¹(y)) = y)
        @test all(x -> f_inv(f_fwd(x)) == x, A_bij)
        @test all(y -> f_fwd(f_inv(y)) == y, B_bij)
        # Non-injective and non-surjective maps must fail bijective_formula
        @test evaluate(bij_fwd, (A = A_bij, B = B_bij, f = _ -> 10)) == false
        @test evaluate(bij_fwd, (A = A_bij, B = FiniteCivicSet([10, 20, 30]), f = f_fwd)) == false

        trans = transitive_formula(:lt, :S)
        @test evaluate(trans, (S = FiniteCivicSet([1, 2, 3]), lt = <)) == true

        sub_small = FiniteCivicSet([1, 2])
        sup_large = FiniteCivicSet([1, 2, 3])
        disj_set  = FiniteCivicSet([4, 5])

        @test evaluate(subset_formula(:A, :B), (A=sub_small, B=sup_large)) == true
        @test evaluate(subset_formula(:A, :B), (A=sup_large, B=sub_small)) == false

        @test evaluate(disjoint_formula(:A, :B), (A=sub_small, B=disj_set)) == true
        @test evaluate(disjoint_formula(:A, :B), (A=sub_small, B=sup_large)) == false

        @test evaluate(set_equality_formula(:A, :B), (A=sub_small, B=FiniteCivicSet([1, 2]))) == true
        @test evaluate(set_equality_formula(:A, :B), (A=sub_small, B=sup_large)) == false
        @test evaluate(set_equality_formula(:A, :B), (A=sup_large, B=sub_small)) == false

        @test evaluate(domain_restriction_formula(:f, :A, :B), (A=sub_small, B=sup_large, f = x -> x + 1)) == true
        @test evaluate(domain_restriction_formula(:f, :A, :B), (A=sub_small, B=sup_large, f = x -> x + 5)) == false

        @test evaluate(closure_formula(:f, :A), (A=sub_small, f = x -> x == 1 ? 2 : 1)) == true
        @test evaluate(closure_formula(:f, :A), (A=sub_small, f = x -> x + 1)) == false

        # Free-variable introspection & capture-avoiding substitution
        guard = ForAllFormula(:r, :Booked, EqualityAtom(FuncTerm(:σ, VarTerm(:r)), ConstTerm(:Ready)))
        @test free_vars(guard) == Set([:Booked, :σ, :Ready])
        @test_throws ErrorException validate_env(guard, (Booked = FiniteCivicSet([:R101]),))

        atom_rule = EqualityAtom(FuncTerm(:σ, VarTerm(:r)), ConstTerm(:Ready))
        specialized = substitute(atom_rule, :r, ConstTerm(:R101))
        @test render(specialized) == "σ(R101) = Ready"

        # End-to-end integration: ActiveLedger + CivicSet + CivicFiber + FOL (∃! & ∀)
        ledger = ActiveLedger(:Integration_Epoch)
        U_R = [:R101, :R102, :R103]
        σ = IndexedFiber(U_R, [:Ready, :Ready, :Dirty])

        booked_valid = FiniteCivicSet([:R101, :R102])
        res_pass = evaluate_with_ledger(guard, (Booked=booked_valid, σ=σ, Ready=:Ready); ledger=ledger)
        @test res_pass isa Valid{Bool}
        @test res_pass.value == true

        booked_dirty = FiniteCivicSet([:R101, :R103])
        res_fail = evaluate_with_ledger(guard, (Booked=booked_dirty, σ=σ, Ready=:Ready);
                                        ledger=ledger, code=:DirtyRoomViolation,
                                        note="Check-in readiness guard failed")
        @test res_fail isa Violation
        @test res_fail.code == :DirtyRoomViolation
        @test res_fail.message == "Check-in readiness guard failed (counterexample: r = R103)"
        @test res_fail.signage == "∀r ∈ Booked.(σ(r) = Ready)"
        @test verify_dag(ledger) == true
    end

    # --------------------------------------------------------------------------
    # Adversarial & Boundary Edge-Case Hardening (All 4 Subgrade Modules)
    # --------------------------------------------------------------------------
    @testset "Adversarial & Boundary Edge Cases" begin

        # 1. Provenance.jl — Corrupt DAG Detection & Input Guards
        @testset "Provenance Corrupt DAG & Input Guards" begin
            led = ActiveLedger(:Adversarial_Epoch)
            @test_throws ArgumentError record!(led; source=:Test, operation=:bad, status=:UnknownStatus)
            @test_throws KeyError record!(led; source=:Test, operation=:orphan, parents=[UInt64(999)])

            t1 = record!(led; source=:Gate, operation=:root, note="Valid root")
            t2 = record!(led; source=:Gate, operation=:child, parents=[t1], note="Valid child")
            @test verify_dag(led) == true

            # Tamper test A: Corrupt step depth (Step 99 instead of Step 2)
            tampered_step = ActiveLedger(:Tampered_Step)
            tampered_step.tokens[t1] = led.tokens[t1]
            tampered_step.tokens[t2] = ProvenanceToken(
                t2, :Tampered_Step, led.tokens[t2].timestamp,
                :Gate, :child, :Valid, 99, [t1], "", "Corrupted step"
            )
            tampered_step.ordered_ids = [t1, t2]
            @test_throws ErrorException verify_dag(tampered_step)

            # Tamper test B: Forward/cyclic parent reference (parent ID >= child ID)
            tampered_cycle = ActiveLedger(:Tampered_Cycle)
            tampered_cycle.tokens[t1] = ProvenanceToken(
                t1, :Tampered_Cycle, led.tokens[t1].timestamp,
                :Gate, :root, :Valid, 1, [t2], "", "Cyclic parent"
            )
            tampered_cycle.tokens[t2] = led.tokens[t2]
            tampered_cycle.ordered_ids = [t1, t2]
            @test_throws ErrorException verify_dag(tampered_cycle)

                        # Tamper test C: Causal timestamp inversion (child timestamp < parent timestamp)
            tampered_time = ActiveLedger(:Tampered_Time)
            tampered_time.tokens[t1] = ProvenanceToken(
                t1, :Tampered_Time, DateTime(2026, 12, 26, 12, 0, 0),
                :Gate, :root, :Valid, 1, UInt64[], "", "Later root"
            )
            tampered_time.tokens[t2] = ProvenanceToken(
                t2, :Tampered_Time, DateTime(2026, 12, 26, 11, 0, 0),
                :Gate, :child, :Valid, 2, [t1], "", "Backdated child"
            )
            tampered_time.ordered_ids = [t1, t2]
            @test_throws ErrorException verify_dag(tampered_time)

            # NDJSON export -> import round-trip fidelity + lineage_trail max_depth guard
            ndjson_blob = export_ndjson(led)
            replayed = import_ndjson(ndjson_blob)
            @test length(replayed.ordered_ids) == 2
            @test replayed.tokens[t2].note == "Valid child"
            @test occursin("truncated at max_depth=0", lineage_trail(led, t2, 0; max_depth=0))

            # Variadic combine_results across 3 parallel branches preserves all warnings & parent IDs
            w_b1 = Warning(1, [:W1], "Warn 1", t1)
            w_b2 = Warning(2, [:W2], "Warn 2", t2)
            v_b3 = Valid(3, t2)
            merged_3 = combine_results(w_b1, w_b2, v_b3) do vals, pids
                @test vals == (1, 2, 3)
                @test length(pids) == 3
                return Valid(sum(vals), t2)
            end
            @test merged_3 isa Warning{Int}
            @test merged_3.value == 6
            @test merged_3.warnings == [:W1, :W2]
        end

        # 2. CivicSet.jl — Empty Sets, Different Carrier Universes & Infinite Products
        @testset "CivicSet Boundary & Mixed-Universe Edge Cases" begin
            led = NullLedger()
            empty_f = FiniteCivicSet{Int}()

            # Empty set boundaries: 𝒫(∅) = {∅}, f(∅) = ∅, ∅ × A = ∅
            p_empty = civic_powerset(empty_f; ledger=led).value
            @test civic_cardinality(p_empty) == 1
            @test empty_f ∈ p_empty

            img_empty = civic_image(x -> x + 1, empty_f; ledger=led).value
            @test civic_isempty(img_empty) == true

            prod_empty = civic_product(empty_f, FiniteCivicSet([1, 2, 3]); ledger=led).value
            @test civic_isempty(prod_empty) == true

            # Two BitCivicSets with different carrier universes fall back to FiniteCivicSet
            b_u1 = BitCivicSet([1, 2, 3, 4], [2, 3])
            b_u2 = BitCivicSet([3, 4, 5, 6], [3, 5])
            inter_diff_u = civic_intersect(b_u1, b_u2; ledger=led).value
            @test inter_diff_u isa FiniteCivicSet{Int}
            @test collect(inter_diff_u) == [3]

            union_diff_u = civic_union(b_u1, b_u2; ledger=led).value
            @test union_diff_u isa FiniteCivicSet{Int}
            @test civic_equal(union_diff_u, FiniteCivicSet([2, 3, 5])) == true

            # PredicateSet complement & infinite Cartesian product (0-byte lazy evaluation)
            evens = PredicateSet{Int}(iseven, "iseven")
            odds  = civic_complement(evens; ledger=led).value
            @test (3 ∈ odds) == true
            @test (4 ∈ odds) == false

            nat = InfiniteGeneratorSet{Int}(x -> x >= 1, "ℕ")
            inf_prod = civic_product(nat, evens; ledger=led).value
            @test ((5, 8) ∈ inf_prod) == true
            @test ((5, 7) ∈ inf_prod) == false
            @test ((-1, 8) ∈ inf_prod) == false

            # Explicit heterogeneous ZFC sets (FiniteCivicSet{Any}) & codomain preservation
            het_a = FiniteCivicSet{Any}([1, "alpha", :OR_1]; label="Mixed_A")
            het_b = FiniteCivicSet{Any}(["alpha", :OR_2, 42]; label="Mixed_B")
            @test civic_equal(civic_intersect(het_a, het_b; ledger=led).value, FiniteCivicSet{Any}(["alpha"])) == true
            @test civic_cardinality(civic_union(het_a, het_b; ledger=led).value) == 5

            img_preserved = civic_image(x -> 1, het_a; codomain=Any, ledger=led).value
            @test img_preserved isa FiniteCivicSet{Any}
            @test civic_equal(civic_union(img_preserved, het_b; ledger=led).value, FiniteCivicSet{Any}([1, "alpha", :OR_2, 42])) == true

            # Minimal CompositeCivicSet (child-pointer set of sets)
            c_int = BitCivicSet([1, 2, 3, 4], [1, 2]; label="Ints")
            c_str = FiniteCivicSet(["alpha", "beta"]; label="Strings")
            c_mix = FiniteCivicSet{Any}([2, "beta", :Shared]; label="Overlap")

            comp = CompositeCivicSet((c_int, c_str, c_mix); label="MultiScope")
            @test IsFinite(typeof(comp)) isa FiniteTrait
            @test (1 ∈ comp) == true
            @test ("alpha" ∈ comp) == true
            @test (:Shared ∈ comp) == true
            @test (99 ∈ comp) == false
            # Deduplicates overlapping elements across children: {1, 2, "alpha", "beta", :Shared} -> 5
            @test civic_cardinality(comp) == 5

            # Nested CompositeCivicSet flattens automatically to depth 1
            comp_nested = CompositeCivicSet((comp, FiniteCivicSet([:Extra])))
            @test length(comp_nested.children) == 4

            # Infinite child propagates InfiniteTrait automatically
            comp_inf = CompositeCivicSet((c_int, nat); label="WithInf")
            @test IsFinite(typeof(comp_inf)) isa InfiniteTrait
            @test (500 ∈ comp_inf) == true
            @test civic_cardinality(comp_inf) == :CountablyInfinite
            @test_throws ErrorException civic_isempty(comp_inf)

            # FOL universal quantification works natively over finite CompositeCivicSet
            comp_law = ForAllFormula(:x, :Scope, PredicateAtom(:valid_item, VarTerm(:x)))
            @test evaluate(comp_law, (Scope = comp, valid_item = x -> x !== nothing)) == true

            # Asymmetric CompositeCivicSet <-> Typed BitCivicSet narrowing
            narrowed = civic_intersect(comp, c_int; ledger=led).value
            @test narrowed isa BitCivicSet{Int}
            @test collect(narrowed) == [1, 2]

            # Structural equality & hash on CompositeCivicSet (independent of grouping/label)
            comp_alt = CompositeCivicSet((FiniteCivicSet([1, "alpha"]; label="G1"),
                                          FiniteCivicSet{Any}([2, "beta", :Shared]; label="G2"));
            label="DifferentLabel")
            @test comp == comp_alt
            @test hash(comp) == hash(comp_alt)

            # Relative complement U \ A works across FiniteCivicSet and CompositeCivicSet
            u_rel = FiniteCivicSet{Any}([1, 2, "alpha", "beta", :Shared, :Extra]; label="U_Rel")
            rel_comp = civic_complement(comp, u_rel; ledger=led).value
            @test civic_equal(rel_comp, FiniteCivicSet{Any}([:Extra])) == true

            # Asymmetric relational predicates between CompositeCivicSet and typed sets
            @test civic_issubset(c_int, comp) == true
            @test civic_ispropersubset(c_int, comp) == true
            @test civic_isdisjoint(FiniteCivicSet([99, 100]), comp) == true
            @test civic_equal(CompositeCivicSet((c_int,)), c_int) == true
            @test_throws MethodError civic_issubset(FiniteCivicSet([1]), FiniteCivicSet(["a"]))

            # Issue A & B: Unified extensional == and hash across carrier orderings & representations
            bit_ord1 = BitCivicSet([1, 2, 3], [1, 2])
            bit_ord2 = BitCivicSet([3, 2, 1], [1, 2])
            fin_12   = FiniteCivicSet([1, 2])
            comp_12  = CompositeCivicSet((FiniteCivicSet([2]), FiniteCivicSet([1])))
            @test bit_ord1 == bit_ord2 == fin_12 == comp_12
            @test hash(bit_ord1) == hash(bit_ord2) == hash(fin_12) == hash(comp_12)

            # Issue D: Public BitCivicSet{T} constructor guards against corrupted index_map
            bad_map = Dict(1 => 2, 2 => 1)
            @test_throws ArgumentError BitCivicSet{Int}([1, 2], bad_map, BitSet([1]))

            # Point 4: Hard bit-shift ceiling in civic_powerset prevents 1 << n integer overflow
            @test_throws ArgumentError civic_powerset(fin_12; max_elements=63, ledger=led)

            # Defensive ownership: mutating caller containers after construction cannot corrupt sets/hashes
            raw_set = Set([10, 20])
            f_owned = FiniteCivicSet{Int}(raw_set)
            h_before = hash(f_owned)
            push!(raw_set, 999)
            @test !(999 ∈ f_owned)
            @test hash(f_owned) == h_before

            raw_u = [:A, :B, :C]
            b_owned = BitCivicSet(raw_u, [:A, :B])
            raw_u[1] = :MUTATED
            @test (:A ∈ b_owned) == true
            @test !(:MUTATED ∈ b_owned)

        end

        # 3. CivicFiber.jl — Partial DictFibers & Dimension Guards
        @testset "CivicFiber Partial Domain & Dimension Guards" begin
            led = NullLedger()
            partial_dict = DictFiber(Dict(:A => 100, :B => 200))
            @test partial_dict(:A) == 100
            @test_throws KeyError partial_dict(:Z)

            @test_throws DimensionMismatch IndexedFiber([:A, :B], [1, 2, 3])
            @test_throws ArgumentError IndexedFiber([:A, :A], [1, 2])

            # ConstantFiber{B, V} promotion preserves Union / Any codomain V
            c_union = ConstantFiber{Symbol, Union{Symbol, Int}}(:Pending; label="mixed_status")
            p_union = promote_indexed(c_union, [:A, :B], :B, 404; ledger=led).value
            @test p_union(:A) == :Pending
            @test p_union(:B) == 404

            # Domain key introspection & domain-guarded where_fiber (no KeyError on unknown keys)
            idx_f = IndexedFiber([:R101, :R102], [:Ready, :Dirty]; label="room_state")
            @test has_fiber_key(idx_f, :R101) == true
            @test has_fiber_key(idx_f, :R999) == false
            @test has_fiber_key(partial_dict, :A) == true
            @test has_fiber_key(partial_dict, :Z) == false

            ready_f = where_fiber(idx_f, ==(:Ready))
            @test (:R101 ∈ ready_f) == true
            @test (:R999 ∈ ready_f) == false

            # Seamless set_fiber directly on ConstantFiber (auto-promotes to DictFiber or IndexedFiber)
            c_base = ConstantFiber{Symbol, Symbol}(:Idle; label="unit_state")
            d_prom = set_fiber(c_base, :U1, :Active; ledger=led).value
            @test d_prom isa DictFiber{Symbol, Symbol}
            @test d_prom(:U1) == :Active
            @test d_prom(:U2) == :Idle

            # PiecewiseFiber routing & copy-on-write updates across CompositeCivicSet domains
            f_ints = IndexedFiber([1, 2], ["One", "Two"]; label="int_names")
            f_strs = DictFiber(Dict("alpha" => :GreekAlpha); label="str_tags")
            pw = PiecewiseFiber((f_ints, f_strs); label="MultiFiber")

            @test has_fiber_key(pw, 1) == true
            @test has_fiber_key(pw, "alpha") == true
            @test has_fiber_key(pw, :Missing) == false
            @test pw(1) == "One"
            @test pw("alpha") == :GreekAlpha
            @test_throws KeyError pw(:Missing)

            pw_next = set_fiber(pw, 2, "TwoUpdated"; ledger=led).value
            @test pw_next(2) == "TwoUpdated"
            @test pw(2) == "Two" # Original snapshot strictly unmutated

            # restrict_fiber interops cleanly with CompositeCivicSet
            comp_dom = CompositeCivicSet((FiniteCivicSet([1]), FiniteCivicSet(["alpha"])))
            pw_rest = restrict_fiber(pw, comp_dom)
            @test pw_rest(1) == "One"
            @test pw_rest("alpha") == :GreekAlpha
            @test_throws DomainError pw_rest(2)

            # RestrictedFiber preserves exact domain boundary for has_fiber_key, where_fiber & PiecewiseFiber
            @test pw_rest isa RestrictedFiber
            @test has_fiber_key(pw_rest, 1) == true
            @test has_fiber_key(pw_rest, 2) == false # In base fiber, but outside CompositeCivicSet scope!

            scoped_pullback = where_fiber(pw_rest, v -> v == "One" || v == :GreekAlpha)
            @test (1 ∈ scoped_pullback) == true
            @test (2 ∈ scoped_pullback) == false # Safely false without DomainError

            # Layered PiecewiseFiber: composite-scoped override on top of baseline fiber
            baseline_all = ConstantFiber{Any, Any}(:DefaultScope; label="baseline")
            layered_pw = PiecewiseFiber((pw_rest, baseline_all); label="ScopedOverride")
            @test layered_pw(1) == "One"           # Inside composite scope -> uses pw_rest
            @test layered_pw(2) == :DefaultScope # Outside composite scope -> falls through cleanly!

        end

        # 4. FOL.jl — Remaining Connectives, Relational Laws, Shadowed Substitution & ∃!
        @testset "FOL Remaining Connectives, Shadowing & Unique Existence" begin
            P = PredicateAtom(:p, VarTerm(:x))
            Q = PredicateAtom(:q, VarTerm(:x))
            envs = [(x=i, p = v -> v in (1, 2), q = v -> v in (1, 3)) for i in 1:4]

            # Remaining 4 derived truth-functional connectives
            @test [evaluate(nonimplication(P, Q), e) for e in envs]          == [false, true, false, false]
            @test [evaluate(converse(P, Q), e) for e in envs]                == [true, true, false, true]
            @test [evaluate(converse_nonimplication(P, Q), e) for e in envs] == [false, false, true, false]
            @test [evaluate(nonequivalence(P, Q), e) for e in envs]          == [false, true, true, false]

            # Relational & involution laws
            S = FiniteCivicSet([1, 2, 3])
            @test evaluate(reflexive_formula(:le, :S), (S=S, le=<=)) == true
            @test evaluate(antisymmetric_formula(:le, :S), (S=S, le=<=)) == true
            @test evaluate(symmetric_formula(:eq, :S), (S=S, eq= ==)) == true

            inv_dom = FiniteCivicSet([true, false])
            @test evaluate(involution_formula(:not_fn, :B), (B=inv_dom, not_fn=!)) == true

            # Capture-avoiding substitution respects bound variable shadowing
            shadowed = ForAllFormula(:x, :D, EqualityAtom(VarTerm(:x), VarTerm(:y)))
            subbed = substitute(shadowed, :x, ConstTerm(:A))
            @test render(subbed) == "∀x ∈ D.(x = y)" # Inner bound `x` must NOT be replaced!
            subbed_free = substitute(shadowed, :y, ConstTerm(:A))
            @test render(subbed_free) == "∀x ∈ D.(x = A)"

            # ExistsUniqueFormula (∃!) across 0, 1, and 2 matches + InfiniteTrait guard
            uniq_law = ExistsUniqueFormula(:x, :D, PredicateAtom(:is_winner, VarTerm(:x)))
            @test evaluate(uniq_law, (D=FiniteCivicSet([1, 2, 3]), is_winner = ==(9))) == false # 0 matches
            @test evaluate(uniq_law, (D=FiniteCivicSet([1, 2, 3]), is_winner = ==(2))) == true  # 1 match
            @test evaluate(uniq_law, (D=FiniteCivicSet([1, 2, 3]), is_winner = >(1)))  == false # 2 matches

            nat = InfiniteGeneratorSet{Int}(x -> x >= 1, "ℕ")
            @test_throws ErrorException evaluate(uniq_law, (D=nat, is_winner = ==(1)))

            # True capture-avoiding α-renaming when replacement contains free variable matching bound quantifier
            capture_risk = ForAllFormula(:x, :D, EqualityAtom(VarTerm(:x), VarTerm(:y)))
            alpha_subbed = substitute(capture_risk, :y, VarTerm(:x))
            @test render(alpha_subbed) == "∀x_1 ∈ D.(x_1 = x)"

            # Multi-variable nested counterexample extraction (∀x. ∀y. ... and AndFormula conjunctions)
            non_inj = bijective_formula(:f, :A, :B)
            w_non_inj = find_counterexample(non_inj, (A=FiniteCivicSet([1, 2]), B=FiniteCivicSet([10]), f=_ -> 10))
            @test w_non_inj in ("x = 1, y = 2", "x = 2, y = 1")

            # Empty-domain classical quantifier semantics (∀x ∈ ∅ == true, ∃x ∈ ∅ == false, ∃!x ∈ ∅ == false)
            empty_dom = FiniteCivicSet{Int}()
            @test evaluate(ForAllFormula(:x, :E, PredicateAtom(:p, VarTerm(:x))), (E=empty_dom, p=_ -> false)) == true
            @test evaluate(ExistsFormula(:x, :E, PredicateAtom(:p, VarTerm(:x))), (E=empty_dom, p=_ -> true)) == false
            @test evaluate(ExistsUniqueFormula(:x, :E, PredicateAtom(:p, VarTerm(:x))), (E=empty_dom, p=_ -> true)) == false

            # Dynamic AbstractDict{Symbol} environment support
            dict_env = Dict{Symbol, Any}(:E => empty_dom, :p => _ -> false)
            @test evaluate(ForAllFormula(:x, :E, PredicateAtom(:p, VarTerm(:x))), dict_env) == true

        end
    end
end
