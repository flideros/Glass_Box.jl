# ==============================================================================
# Glass_Box — Phase 2: Structural Fill Stress Benchmark
# Script: sandbox/interval_stress_test.jl
#
# Stress-tests Interval.jl across:
#   1. 64 mixed-topology (4×4 × Discrete/Dense) intersection & equality pairs
#   2. Exhaustive 13×13 (169-cell) Allen transitivity composition + 1,300
#      randomized concrete interval witness checks
#   3. 10,000-slice timeline coalescing, carving, complement & slice folds
#   4. Dense Rational{Int} multi-puncture sets & unbounded Date rays
#   5. 4D IntervalBox{4, Rational{Int}} & FOL + ActiveLedger DAG verification
# ==============================================================================

using Test
using Dates
using Printf
using Random

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("=========================================================================")
println(" Glass_Box — Phase 2 Stress Benchmark: Interval.jl")
println("=========================================================================")

# ------------------------------------------------------------------------------
# 4×4 Mixed-Topology Matrix (Discrete Int vs. Dense Rational{Int})
# ------------------------------------------------------------------------------
t0 = time_ns()
disc_variants = [
    HalfOpenInterval(2, 6),
    ClosedInterval(2, 5),
    OpenInterval(1, 6),
    LeftOpenInterval(1, 5),
]
# All four represent {2, 3, 4, 5} on DiscreteTopology Int!
for a in disc_variants, b in disc_variants
    @test a == b
    @test hash(a) == hash(b)
    @test interval_intersect(a, b) == HalfOpenInterval(2, 6)
end

dense_variants = [
    HalfOpenInterval(0//1, 1//1),
    ClosedInterval(0//1, 1//1),
    OpenInterval(0//1, 1//1),
    LeftOpenInterval(0//1, 1//1),
]
dense_inter_count = 0
for a in dense_variants, b in dense_variants
    inter = interval_intersect(a, b)
    @test measure(inter) == 1//1
    global dense_inter_count += 1
end
# Distinct boundary topologies on DenseTopology are never equal
for i in 1:4, j in 1:4
    @test (dense_variants[i] == dense_variants[j]) == (i == j)
end
dt1 = (time_ns() - t0) / 1e6
@printf("[1/5] 4×4 Topology Matrix (32 discrete + %d dense pairs) passed in %.2f ms\n",
    dense_inter_count, dt1)

# ------------------------------------------------------------------------------
# Exhaustive 13×13 Allen Composition Table + 1,300 Concrete Witnesses
# ------------------------------------------------------------------------------
t0 = time_ns()
rng = MersenneTwister(20260704)

# Verify all 169 table entries exist, are non-empty subsets of ALLEN_RELATIONS,
# and obey converse duality: compose(r1, r2) == converse.(compose(conv(r2), conv(r1)))
all_rels_set = FiniteCivicSet(collect(ALLEN_RELATIONS); label="ALLEN_RELATIONS")
for r1 in ALLEN_RELATIONS, r2 in ALLEN_RELATIONS
    comp = allen_compose(r1, r2)
    @test !isempty(comp)
    @test issubset(comp, all_rels_set)

    dual = allen_compose(allen_converse(r2), allen_converse(r1))
    dual_conv = FiniteCivicSet([allen_converse(r) for r in collect(dual)])
    @test comp == dual_conv
end

# Generate 1,300 randomized concrete interval triples (A, B, C) and verify
# allen_relation(A, C) ∈ allen_compose(allen_relation(A, B), allen_relation(B, C))
witness_checks = 0
for _ in 1:1_300
    pts = sort(rand(rng, 1:25, 6))
    a1, a2 = pts[rand(rng, 1:3)], pts[rand(rng, 4:6)]
    b1, b2 = pts[rand(rng, 1:3)], pts[rand(rng, 4:6)]
    c1, c2 = pts[rand(rng, 1:3)], pts[rand(rng, 4:6)]
    (a1 == a2 || b1 == b2 || c1 == c2) && continue

    A = HalfOpenInterval(a1, a2)
    B = HalfOpenInterval(b1, b2)
    C = HalfOpenInterval(c1, c2)
    r_ab = allen_relation(A, B)
    r_bc = allen_relation(B, C)
    r_ac = allen_relation(A, C)
    @test r_ac in allen_compose(r_ab, r_bc)
    global witness_checks += 1
end
dt2 = (time_ns() - t0) / 1e6
@printf("[2/5] Allen 13×13 Duality (169 cells) + %d randomized triples passed in %.2f ms\n",
    witness_checks, dt2)

# ------------------------------------------------------------------------------
# 10,000-Slice Timeline Coalescing, Carving & Complement Conservation
# ------------------------------------------------------------------------------
t0 = time_ns()
N_slices = 10_000
horizon = HalfOpenInterval(0, 2 * N_slices)

# Construct 10,000 touching slices [0, 2), [2, 4), ..., [19998, 20000) in shuffled order
raw_slices = [HalfOpenInterval(2 * (i - 1), 2 * i) for i in 1:N_slices]
shuffle!(rng, raw_slices)

coalesced = IntervalSet(raw_slices)
@test length(slices(coalesced)) == 1
@test slices(coalesced)[1] == horizon

# Carve 2,500 unit gaps [4k + 1, 4k + 2) out of the 20,000-unit horizon
blackouts = IntervalSet([HalfOpenInterval(4 * (k - 1) + 1, 4 * (k - 1) + 2) for k in 1:2_500])
available = civic_diff(coalesced, blackouts).value
@test length(slices(available)) == 2_501
@test measure(available) == 2 * N_slices - 2_500

# Verify Boolean complement law: available ∪ (horizon \ available) == horizon
comp = civic_complement(available, horizon).value
@test comp == blackouts
@test civic_union(available, comp).value == coalesced

# Zero-allocation slice fold across all 2,501 disjoint fragments
folded_measure = fold_slices((acc, iv) -> acc + measure(iv), available; init=0)
@test folded_measure == 17_500
dt3 = (time_ns() - t0) / 1e6
@printf("[3/5] 10,000-Slice Coalesce, 2,500-Gap Carve & Complement passed in %.2f ms\n", dt3)

# ------------------------------------------------------------------------------
# Dense Multi-Puncture Rational{Int} & Unbounded Date Rays
# ------------------------------------------------------------------------------
t0 = time_ns()
unit_closed = IntervalSet(ClosedInterval(0//1, 1//1))
# Remove exact rational points 1//4, 1//2, 3//4 as singleton ClosedIntervals
punctures = IntervalSet([
    ClosedInterval(1//4, 1//4),
    ClosedInterval(1//2, 1//2),
    ClosedInterval(3//4, 3//4),
])
swiss_cheese = civic_diff(unit_closed, punctures).value
@test length(slices(swiss_cheese)) == 4
@test !(1//4 in swiss_cheese)
@test !(1//2 in swiss_cheese)
@test !(3//4 in swiss_cheese)
@test 1//8 in swiss_cheese
@test 5//8 in swiss_cheese
@test measure(swiss_cheese) == 1//1

# Unbounded Date rays
era_open = RightRayInterval(Date(2026, 1, 1); closed=true)
era_close = LeftRayInterval(Date(2027, 1, 1); closed=false)
fiscal_2026 = interval_intersect(era_open, era_close)
@test fiscal_2026 == HalfOpenInterval(Date(2026, 1, 1), Date(2027, 1, 1))
@test measure(fiscal_2026) == Day(365)
dt4 = (time_ns() - t0) / 1e6
@printf("[4/5] Dense Rational{Int} Multi-Puncture & Date Rays passed in %.2f ms\n", dt4)

# ------------------------------------------------------------------------------
# 4D IntervalBox{4, Rational{Int}} & ActiveLedger Provenance Lineage
# ------------------------------------------------------------------------------
t0 = time_ns()
spec_box = IntervalBox(
    ClosedInterval(0//1, 50//1000; label="moisture"),
    ClosedInterval(34//1, 40//1; label="temp_F"),
    HalfOpenInterval(80//100, 100//100; label="grade_score"),
    ClosedInterval(100//1, 50000//1; label="lot_lbs"),
)
batch_box = IntervalBox(
    ClosedInterval(42//1000, 55//1000; label="moisture"),
    ClosedInterval(35//1, 38//1; label="temp_F"),
    HalfOpenInterval(85//100, 98//100; label="grade_score"),
    ClosedInterval(500//1, 10000//1; label="lot_lbs"),
)
overlap_box = box_intersect(spec_box, batch_box)
@test !isempty(overlap_box)
@test (48//1000, 36//1, 90//100, 5000//1) in overlap_box
@test !((52//1000, 36//1, 90//100, 5000//1) in overlap_box)

# Full provenance DAG + FOL verification
ledger = ActiveLedger(:IntervalStressAudit)
r1 = half_open_interval(Date(2026, 8, 1), Date(2026, 8, 5); label="Leg1", ledger=ledger)
r2 = half_open_interval(Date(2026, 8, 5), Date(2026, 8, 10); label="Leg2", ledger=ledger)
r3 = coalesce_intervals(r1.value, r2.value; ledger=ledger, parents=[r1.token_id, r2.token_id])
@test r3 isa Valid

stay_days = r3.value
daily_rate = ConstantFiber{Date, Rational{Int}}(195//1; label="daily_rate")
law = ForAllFormula(:d, :Stay,
    EqualityAtom(FuncTerm(:daily_rate, VarTerm(:d)), ConstTerm(:target_rate)))
res = evaluate_with_ledger(
    law,
    (Stay=stay_days, daily_rate=daily_rate, target_rate=195//1);
    ledger=ledger,
    parents=[r3.token_id],
    note="Verify uniform daily rate across coalesced 9-night stay",
)
@test res isa Valid
@test verify_dag(ledger)
dt5 = (time_ns() - t0) / 1e6
@printf("[5/5] 4D IntervalBox{4, Rational} & FOL Causal DAG passed in %.2f ms\n", dt5)

println("=========================================================================")
@printf(" ALL 5 INTERVAL STRESS BENCHMARKS PASSED (Total: %.2f ms)\n", dt1 + dt2 + dt3 + dt4 + dt5)
println("=========================================================================")
