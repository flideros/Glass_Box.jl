struct CustomExactCents
    cents::Int
end
Base.zero(::Type{CustomExactCents}) = CustomExactCents(0)
Base.zero(::CustomExactCents) = CustomExactCents(0)
Base.iszero(x::CustomExactCents) = x.cents == 0
Base.:+(a::CustomExactCents, b::CustomExactCents) = CustomExactCents(a.cents + b.cents)
Base.:-(a::CustomExactCents, b::CustomExactCents) = CustomExactCents(a.cents - b.cents)
Base.:*(k::Integer, a::CustomExactCents) = CustomExactCents(k * a.cents)
Base.:*(a::CustomExactCents, k::Integer) = CustomExactCents(a.cents * k)
Base.:<(a::CustomExactCents, b::CustomExactCents) = a.cents < b.cents
Base.isless(a::CustomExactCents, b::CustomExactCents) = a.cents < b.cents
Base.fld(a::CustomExactCents, b::CustomExactCents) = fld(a.cents, b.cents)

@testset "Phase 2: Structural Fill Verification Suite" begin

    @testset "Module 1: Interval.jl — Order Topology, IntervalSet & Allen Algebra" begin
        @testset "1. Domain Topology Traits & Endpoint Hygiene" begin
            @test domain_topology(Int) == DiscreteTopology()
            @test domain_topology(Date) == DiscreteTopology()
            @test domain_topology(Float64) == DenseTopology()
            @test domain_topology(Rational{Int}) == DenseTopology()
            @test domain_topology(DateTime) == DenseTopology()

            @test atomic_step(Int) == 1
            @test atomic_step(Date) == Day(1)
            @test can_step_forward(10) == true
            @test can_step_forward(typemax(Int)) == false

            ledger = ActiveLedger(:IntervalTest)
            bad_nan = half_open_interval(NaN, 5.0; ledger=ledger)
            @test bad_nan isa Violation
            @test bad_nan.code == :InvalidEndpoint

            bad_ord = half_open_interval(10, 5; ledger=ledger)
            @test bad_ord isa Violation
            @test bad_ord.code == :InvalidInterval

            z_neg = HalfOpenInterval(-0.0, 1.0)
            z_pos = HalfOpenInterval(0.0, 1.0)
            @test z_neg == z_pos
            @test hash(z_neg) == hash(z_pos)
            @test length(ledger.tokens) == 2
        end

        @testset "2. Order-Topology Interval Types & Discrete Emptiness" begin
            ho = HalfOpenInterval(10, 15)
            @test 10 in ho
            @test 14 in ho
            @test !(15 in ho)
            @test measure(ho) == 5
            @test length(ho) == 5
            @test collect(ho) == [10, 11, 12, 13, 14]

            # Discrete OpenInterval(1, 2) is empty; Dense OpenInterval(1.0, 2.0) is non-empty
            @test isempty(OpenInterval(1, 2))
            @test !isempty(OpenInterval(1.0, 2.0))
            @test 1.5 in OpenInterval(1.0, 2.0)

            # Closed singleton {3} equals HalfOpenInterval(3, 4) on discrete Int
            c3 = ClosedInterval(3, 3)
            @test !isempty(c3)
            @test 3 in c3
            @test measure(c3) == 0
            @test length(c3) == 1
            @test c3 == HalfOpenInterval(3, 4)
            @test hash(c3) == hash(HalfOpenInterval(3, 4))

            # All empty intervals of the same type are extensionally equal
            @test HalfOpenInterval(5, 5) == OpenInterval(1, 2)
            @test hash(HalfOpenInterval(5, 5)) == hash(OpenInterval(1, 2))

            # Overflow protection at typemax(Int)
            @test_throws OverflowError to_half_open(ClosedInterval(1, typemax(Int)))

            # Unbounded rays on Date (no typemax(Date) required)
            ray_r = RightRayInterval(Date(2026, 1, 1); closed=true)
            ray_l = LeftRayInterval(Date(2026, 1, 10); closed=false)
            @test Date(2026, 1, 1) in ray_r
            @test !(Date(2025, 12, 31) in ray_r)
            @test Date(2026, 1, 9) in ray_l
            @test !(Date(2026, 1, 10) in ray_l)
            @test IsFinite(typeof(ray_r)) == InfiniteTrait()
            @test measure(ray_r) == Inf

            inter_rays = interval_intersect(ray_r, ray_l)
            @test inter_rays == HalfOpenInterval(Date(2026, 1, 1), Date(2026, 1, 10))
        end

        @testset "3. Splitting, Coalescing & Mixed-Topology Intersections" begin
            stay = HalfOpenInterval(Date(2026, 6, 10), Date(2026, 6, 18))
            s1, s2 = split_at(stay, Date(2026, 6, 15))
            @test s1 == HalfOpenInterval(Date(2026, 6, 10), Date(2026, 6, 15))
            @test s2 == HalfOpenInterval(Date(2026, 6, 15), Date(2026, 6, 18))
            @test isempty(interval_intersect(s1, s2))

            ledger = ActiveLedger(:CoalesceAudit)
            merged = coalesce_intervals(s1, s2; ledger=ledger)
            @test merged isa Valid
            @test merged.value == stay

            gap_err = coalesce_intervals(HalfOpenInterval(1, 3), HalfOpenInterval(4, 6); ledger=ledger)
            @test gap_err isa Violation
            @test gap_err.code == :DisjointIntervals

            # Dense mixed-topology intersection
            @test isempty(interval_intersect(HalfOpenInterval(1.0, 5.0), ClosedInterval(5.0, 8.0)))
            @test interval_intersect(ClosedInterval(1.0, 5.0), ClosedInterval(5.0, 8.0)) == ClosedInterval(5.0, 5.0)
        end

        @testset "4. Canonical IntervalSet{T}, Dense Punctures, Refinement & Slice Folding" begin
            a = IntervalSet([HalfOpenInterval(10, 15), HalfOpenInterval(15, 18)])
            @test length(slices(a)) == 1
            @test slices(a)[1] == HalfOpenInterval(10, 18)

            carved = civic_diff(a, IntervalSet(HalfOpenInterval(12, 14))).value
            @test length(slices(carved)) == 2
            @test slices(carved) == [HalfOpenInterval(10, 12), HalfOpenInterval(14, 18)]

            restored = civic_union(carved, IntervalSet(HalfOpenInterval(12, 14))).value
            @test restored == a

            comp = civic_complement(carved, HalfOpenInterval(10, 18)).value
            @test comp == IntervalSet(HalfOpenInterval(12, 14))

            # Dense single-point puncture preservation: [1.0, 3.0) ⊔ (3.0, 5.0)
            punctured = IntervalSet([HalfOpenInterval(1.0, 3.0), OpenInterval(3.0, 5.0)])
            @test length(slices(punctured)) == 2
            @test 2.5 in punctured
            @test !(3.0 in punctured)
            @test 4.0 in punctured

            # Common refinement across overlapping schedules
            sched1 = IntervalSet([HalfOpenInterval(1, 6)])
            sched2 = IntervalSet([HalfOpenInterval(3, 8)])
            ref_grid = common_refinement(sched1, sched2)
            @test slices(ref_grid) == [HalfOpenInterval(1, 8)]

            # Zero-allocation slice fold
            total_days = fold_slices((acc, iv) -> acc + measure(iv), carved; init=0)
            @test total_days == 6
        end

        @testset "5. All 13 Allen Interval Relations & 13×13 Composition" begin
            ref = HalfOpenInterval(10, 20)
            cases = [
                (HalfOpenInterval(1, 5), :before),
                (HalfOpenInterval(25, 30), :after),
                (HalfOpenInterval(5, 10), :meets),
                (HalfOpenInterval(20, 25), :met_by),
                (HalfOpenInterval(5, 15), :overlaps),
                (HalfOpenInterval(15, 25), :overlapped_by),
                (HalfOpenInterval(10, 15), :starts),
                (HalfOpenInterval(10, 25), :started_by),
                (HalfOpenInterval(12, 18), :during),
                (HalfOpenInterval(5, 25), :contains),
                (HalfOpenInterval(15, 20), :finishes),
                (HalfOpenInterval(5, 20), :finished_by),
                (HalfOpenInterval(10, 20), :equals),
            ]
            for (iv, expected) in cases
                rel = allen_relation(iv, ref)
                @test rel == expected
                @test allen_relation(ref, iv) == allen_converse(expected)
            end

            comp = allen_compose(:meets, :during)
            @test :overlaps in comp
            @test :starts in comp
            @test :during in comp
            @test !(:after in comp)
        end

        @testset "6. IntervalBox{2, Rational{Int}} & FOL Integration" begin
            qa_box = IntervalBox(
                ClosedInterval(0//1, 50//1000; label="moisture"),
                ClosedInterval(34//1, 40//1; label="temp_F"),
            )
            @test (46//1000, 36//1) in qa_box
            @test !((54//1000, 36//1) in qa_box)
            @test measure(qa_box) == 300//1000

            # FOL quantification over discrete Date stay interval
            stay = HalfOpenInterval(Date(2026, 7, 1), Date(2026, 7, 4); label="StayWindow")
            rate_fiber = ConstantFiber{Date, Rational{Int}}(225//1; label="rate")
            law = ForAllFormula(:d, :StayWindow,
                                EqualityAtom(FuncTerm(:rate, VarTerm(:d)), ConstTerm(:expected_rate)))
            @test evaluate(law, (StayWindow=stay, rate=rate_fiber, expected_rate=225//1)) == true
        end
    end

    @testset "Module 2: Bags.jl — Semiring-Valued Multisets, Lattice & Petri Transitions" begin
        @testset "1. Construction, Zero Eviction, Duplicates & Extensional Equality" begin
            b1 = CivicBag([:a, :b, :a, :c, :a])
            b2 = CivicBag([:a => 2, :a => 1, :b => 1, :c => 1, :ghost => 0])
            @test b1 == b2
            @test hash(b1) == hash(b2)
            @test !(:ghost in b2)
            @test !("wrong_type" in b2)
            @test multiplicity(b2, :ghost) == 0
            @test multiplicity(b2, "wrong_type") == 0
            @test multiplicity(b2, :a) == 3
            @test count(:b, b2) == 1
            @test cardinality(b2) == 5
            @test length(b2) == 3
            @test support(b2) == FiniteCivicSet([:a, :b, :c])
            @test IsFinite(b2) == FiniteTrait()
            @test IsCountable(b2) == CountableTrait()

            eb = empty_bag(Symbol, Int)
            @test isempty(eb)
            @test cardinality(eb) == 0
            @test empty_bag(Symbol, Rational{Int}) == eb
            @test hash(empty_bag(Symbol, Rational{Int})) == hash(eb)
            @test isempty(CivicBag([:a => -0.0]))
            @test_throws ArgumentError CivicBag([:a => -1])
            @test_throws ArgumentError CivicBag([:a => 5, :a => -2])
            @test_throws ArgumentError CivicBag([:a => NaN])
        end

        @testset "2. Commutative Monoid (+), Distributive Lattice (∪, ∩) & Monus (\\)" begin
            eb = empty_bag(Symbol, Int)
            A = CivicBag([:towel => 4, :pod => 6, :soap => 2])
            B = CivicBag([:towel => 2, :pod => 8, :lotion => 3])
            C = CivicBag([:towel => 1, :lotion => 2])

            @test (A + B) + C == A + (B + C)
            @test A + B == B + A
            @test A + eb == A
            @test (A ∪ A) == A
            @test (A ∩ A) == A
            @test (A ∪ B) == (B ∪ A)
            @test (A ∩ B) == (B ∩ A)
            @test (A ∪ (A ∩ B)) == A
            @test (A ∩ (A ∪ B)) == A
            @test (A ∩ (B ∪ C)) == ((A ∩ B) ∪ (A ∩ C))
            @test (A ∪ (B ∩ C)) == ((A ∪ B) ∩ (A ∪ C))
            @test support(A + B) == civic_union(support(A), support(B)).value
            @test support(A ∩ B) == civic_intersect(support(A), support(B)).value

            rem = setdiff(A, B)
            @test rem == CivicBag([:towel => 2, :soap => 2])
            @test !(:pod in rem) && !(:lotion in rem)

            @test setdiff(A, A) == eb
            @test setdiff(A + B, B) == A
        end

        @testset "3. Subbag Partial Order, Custom Scalar Scaling & User Number Types" begin
            eb = empty_bag(Symbol, Int)
            A = CivicBag([:towel => 4, :pod => 6, :soap => 2])
            rem = CivicBag([:towel => 2])

            @test is_subbag(rem, A)
            @test !is_subbag(A, rem)
            @test is_subbag(A, A)
            @test is_subbag(eb, A)
            @test 0 * A == eb
            @test (1//2) * rem == CivicBag([:towel => 1//1])
            @test rem * 3 == CivicBag([:towel => 6])
            @test_throws ArgumentError (-2) * A

            cb = CivicBag([:room_fee => CustomExactCents(12500), :tax => CustomExactCents(1500)])
            @test cardinality(2 * cb) == CustomExactCents(28000)
            @test max_kits(cb, CivicBag([:room_fee => CustomExactCents(5000)])) == 2
        end

        @testset "4. Rational Multiplicities, Universal Folds, Bottlenecks & Prime Lattice" begin
            # Dozen 4-packs battery scenario: 12 - (3 + 1//2) = 17//2 boxes
            packs_start = CivicBag{Symbol, Rational{Int}}([:AA_4pack => 12//1])
            packs_used  = CivicBag{Symbol, Rational{Int}}([:AA_4pack => 3//1 + 1//2])
            packs_left  = setdiff(packs_start, packs_used)
            @test multiplicity(packs_left, :AA_4pack) == 17//2
            @test cardinality(packs_left) == 17//2

            # Fiber fold, filter & max_kits
            cells_per_sku = DictFiber(Dict(:AA_4pack => 4, :AA_cell => 1); label="cells")
            mixed_stock = CivicBag([:AA_4pack => 8, :AA_cell => 2])
            @test bag_fold(cells_per_sku, mixed_stock) == 34
            @test filter_bag(k -> startswith(string(k), "AA_4"), mixed_stock) == CivicBag([:AA_4pack => 8])

            kit_recipe = CivicBag([:AA_cell => 3, :bulb => 1])
            parts_bin  = CivicBag([:AA_cell => 11, :bulb => 5])
            @test max_kits(parts_bin, kit_recipe) == 3
            @test max_kits(CivicBag([:AA_cell => 11]), kit_recipe) == 0
            @test_throws ArgumentError max_kits(parts_bin, empty_bag(Symbol, Int))

            # Prime factorization lattice: 12 = 2^2 * 3, 18 = 2 * 3^2
            f12 = CivicBag([2 => 2, 3 => 1])
            f18 = CivicBag([2 => 1, 3 => 2])
            @test (f12 + f18) == CivicBag([2 => 3, 3 => 3]) # 216 = 12 * 18
            @test (f12 ∪ f18) == CivicBag([2 => 2, 3 => 2]) # 36  = lcm(12, 18)
            @test (f12 ∩ f18) == CivicBag([2 => 1, 3 => 1]) # 6   = gcd(12, 18)
            @test is_subbag(f12 ∩ f18, f12) && is_subbag(f12, f12 ∪ f18)
        end

        @testset "5. FOL Integration & Petri-Net Provenance Transitions" begin
            A = CivicBag([:towel => 4, :pod => 6, :soap => 2])
            mf = multiplicity_fiber(A)
            U_skus = FiniteCivicSet([:towel, :pod, :soap, :lotion])
            law_min2 = ForAllFormula(:x, :SuppA, PredicateAtom(:geq, FuncTerm(:m, VarTerm(:x)), ConstTerm(:min_qty)))
            @test evaluate(law_min2, (SuppA=support(A), m=mf, geq=(>=), min_qty=2)) == true

            res_fol = evaluate_with_ledger(law_min2, (SuppA=U_skus, m=mf, geq=(>=), min_qty=2))
            @test res_fol isa Violation
            @test occursin("lotion", res_fol.message)

            ledger = ActiveLedger(:BagAudit)
            r_stock = civic_bag([:dirty_room => 1, :clean_towel => 4, :coffee_pod => 2]; ledger=ledger)
            @test r_stock isa Valid
            r_neg = civic_bag([:clean_towel => -3]; ledger=ledger)
            @test r_neg isa Violation
            @test r_neg.code == :NegativeMultiplicity

            pre_turnover  = CivicBag([:dirty_room => 1, :clean_towel => 4, :coffee_pod => 2])
            post_turnover = CivicBag([:ready_room => 1, :soiled_towel => 4])
            r_turn1 = fire_transition(r_stock.value, pre_turnover, post_turnover;
                                      ledger=ledger, parents=[r_stock.token_id], note="Room 101 turnover")
            @test r_turn1 isa Valid
            @test r_turn1.value == post_turnover

            r_turn2 = fire_transition(r_turn1.value, pre_turnover, post_turnover;
                                      ledger=ledger, parents=[r_turn1.token_id], note="Second turnover")
            @test r_turn2 isa Violation
            @test r_turn2.code == :InsufficientBagResource
            @test occursin("clean_towel", r_turn2.message)
            @test verify_dag(ledger)
        end
    end

end
