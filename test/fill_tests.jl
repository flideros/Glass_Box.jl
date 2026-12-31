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

end
