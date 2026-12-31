# ==============================================================================
# Glass_Box — Phase 2 Operational Showcase
# Script: sandbox/interval_scheduling_showcase.jl
#
# Demonstrates Interval.jl integrated with Phase 1 Subgrade primitives:
#   - Causal lineage DAG across interval construction, carving & coalescing
#   - Three-Track Railroad (Valid, Warning, Violation) for stay scheduling
#   - Allen relation checks (:meets vs :overlaps) & FOL date counterexamples
#   - Slice folding for exact Rational{Int} (ℚ) accrual revenue proration
#   - Forensic DAG verification & lossless NDJSON export/import replay
# ==============================================================================

using Test
using Dates
using Printf

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("=========================================================================")
println(" Glass_Box — Phase 2 Showcase: Temporal Interval & Provenance Ledger")
println("=========================================================================")

ledger = ActiveLedger(:JuneSuiteSchedule)

# ------------------------------------------------------------------------------
# Stage 1: Establish Master Horizon & Existing Commitments (Causal Roots)
# ------------------------------------------------------------------------------
r_horizon = half_open_interval(Date(2026, 6, 1), Date(2026, 7, 1);
    label="JuneHorizon", ledger=ledger)
@test r_horizon isa Valid

r_booked1 = half_open_interval(Date(2026, 6, 10), Date(2026, 6, 15);
    label="Res_101", ledger=ledger, parents=[r_horizon.token_id])
r_maint = half_open_interval(Date(2026, 6, 18), Date(2026, 6, 20);
    label="HVAC_Outage", ledger=ledger, parents=[r_horizon.token_id])

# Combine unavailable blocks and compute open sellable inventory via civic_diff
unavail = civic_union(
    IntervalSet(r_booked1.value),
    IntervalSet(r_maint.value);
    ledger=ledger,
    parents=[r_booked1.token_id, r_maint.token_id],
)
open_windows = civic_diff(
    IntervalSet(r_horizon.value),
    unavail.value;
    ledger=ledger,
    parents=[r_horizon.token_id, unavail.token_id],
)

println("[Stage 1] Open sellable windows: ", open_windows.value.label)
@test length(slices(open_windows.value)) == 3

# ------------------------------------------------------------------------------
# Stage 2: Valid Back-to-Back Stay ([2026-06-15, 2026-06-18)) — Exact Seam Match
# ------------------------------------------------------------------------------
r_stay2 = half_open_interval(Date(2026, 6, 15), Date(2026, 6, 18);
    label="Res_102", ledger=ledger, parents=[open_windows.token_id])
stay2 = r_stay2.value

# Verify zero-overlap seam with Res_101 (:meets) and full containment in open_windows
@test allen_relation(r_booked1.value, stay2) == :meets
@test allen_disjoint(r_booked1.value, stay2)

avail_set = open_windows.value
stay_law = ForAllFormula(:d, :CandidateStay,
                         PredicateAtom(:in, VarTerm(:d), ConstTerm(:AvailableWindows)))

res_valid = evaluate_with_ledger(
    stay_law,
    (CandidateStay=stay2, AvailableWindows=avail_set, in=Base.in);
    ledger=ledger,
    parents=[r_stay2.token_id, open_windows.token_id],
    note="Verify Res_102 lies strictly inside open June windows",
)

@test res_valid isa Valid
println("[Stage 2] Res_102 check passed -> ", res_valid)

# Deduct Res_102 from open inventory and verify exact Rational{Int} accrual revenue
open_after_res2 = civic_diff(
    avail_set,
    IntervalSet(stay2);
    ledger=ledger,
    parents=[res_valid.token_id, open_windows.token_id],
)
nightly_rate = 240//1
stay2_revenue = fold_slices((acc, iv) -> acc + (length(iv) * nightly_rate), IntervalSet(stay2); init=0//1)
@test stay2_revenue == 720//1
@printf("[Stage 2] Res_102 exact accrual revenue: %d//%d (\$%.2f)\n",
    numerator(stay2_revenue), denominator(stay2_revenue), Float64(stay2_revenue))

# ------------------------------------------------------------------------------
# Stage 3: Overlapping Booking Attempt ([2026-06-14, 2026-06-17)) -> Violation!
# ------------------------------------------------------------------------------
r_bad = half_open_interval(Date(2026, 6, 14), Date(2026, 6, 17);
    label="Res_103_Conflict", ledger=ledger, parents=[open_after_res2.token_id])
bad_stay = r_bad.value

@test allen_relation(r_booked1.value, bad_stay) == :overlaps

res_conflict = evaluate_with_ledger(
    stay_law,
    (CandidateStay=bad_stay, AvailableWindows=open_after_res2.value, in=Base.in);
    ledger=ledger,
    parents=[r_bad.token_id, open_after_res2.token_id],
    note="Pre-booking availability gate for Res_103",
)
@test res_conflict isa Violation
# Distinguish underlying DAG storage (unique token nodes) from recursive tree view
println("[Stage 3] Ledger DAG structure: ", length(ledger.tokens), " unique tokens (#1..#", length(ledger.tokens), ")")
println("          • Token #1 (JuneHorizon) is stored once as a shared root ancestor.")
println("          • Token #5 (open_windows) is stored once and referenced by multiple downstream steps.")
println("          • Note: Causal edges combine computational inputs (e.g., #5 \\ #6) with logical authorization guards (e.g., #7).")

trail = lineage_trail(ledger, res_conflict.token_id)
println("\n[Stage 3] Recursive lineage tree presentation (expands each parent path; shared ancestors appear per branch):")
println(trail)
@test occursin("JuneHorizon", trail)

# ------------------------------------------------------------------------------
# Stage 4: Forensic DAG Integrity & Lossless NDJSON Serialization Replay
# ------------------------------------------------------------------------------
@test verify_dag(ledger)
ndjson_blob = export_ndjson(ledger)
replayed = import_ndjson(ndjson_blob)
@test verify_dag(replayed)
@test length(replayed.tokens) == length(ledger.tokens)
@test sort(collect(keys(replayed.tokens))) == UInt64.(1:length(ledger.tokens))
println("[Stage 4] DAG verified & NDJSON round-trip replayed (", length(replayed.tokens), " unique DAG nodes)")

# ------------------------------------------------------------------------------
# Stage 5: Unbounded Rays, Closed/Open Tolerances & 2D IntervalBox
# ------------------------------------------------------------------------------
# 1. Unbounded rays on Date (open-ended policy effective date + cutoff ray)
policy_start = RightRayInterval(Date(2026, 6, 1); closed=true, label="SummerPolicyStart")
policy_end   = LeftRayInterval(Date(2026, 9, 1); closed=false, label="SummerPolicyCutoff")
summer_window = interval_intersect(policy_start, policy_end)
@test summer_window == HalfOpenInterval(Date(2026, 6, 1), Date(2026, 9, 1))
println("[Stage 5] Ray intersection: ", policy_start.label, " ∩ ", policy_end.label,
        " -> ", summer_window.label, " (", measure(summer_window), ")")

# 2. ClosedInterval tolerance & Dense Rational{Int} single-point puncture
thermostat_band = ClosedInterval(68//1, 72//1; label="ComfortBand_F")
@test 68//1 in thermostat_band && 72//1 in thermostat_band
println("[Stage 5] Closed tolerance: ", thermostat_band.label,
        " | 68 ∈ band: ", 68//1 in thermostat_band, " | 72 ∈ band: ", 72//1 in thermostat_band)

rate_band = IntervalSet([HalfOpenInterval(1//1, 3//2), OpenInterval(3//2, 2//1)])
@test length(slices(rate_band)) == 2
@test !(3//2 in rate_band)
println("[Stage 5] Dense punctured IntervalSet: ", rate_band.label,
        " | 3//2 ∈ set: ", 3//2 in rate_band, " | 7//4 ∈ set: ", 7//4 in rate_band)

# 3. 2D Cartesian IntervalBox (StayNights × AdvanceNoticeDays)
early_bird_box = IntervalBox(
    ClosedInterval(3//1, 14//1; label="StayNights"),
    LeftOpenInterval(14//1, 90//1; label="AdvanceDays"),
    )
@test (4//1, 21//1) in early_bird_box
@test !((4//1, 14//1) in early_bird_box)
println("[Stage 5] 2D IntervalBox: ", early_bird_box.label,
        " | (4, 21) ∈ box: ", (4//1, 21//1) in early_bird_box,
        " | (4, 14) ∈ box: ", (4//1, 14//1) in early_bird_box)
println("=========================================================================")
