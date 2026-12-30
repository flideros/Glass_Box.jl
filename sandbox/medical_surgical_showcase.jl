# ==============================================================================
# Glass_Box — Comprehensive Subgrade Operational Showcase
# Domain: Regional Surgical Suite & Anesthesiology Shift Operations
# Exercises all 5 CivicSet types, all 6 CivicFiber types, FOL proofs,
# Three-Track Railroad (variadic combine_results), NDJSON replay & DAG Lineage.
# ==============================================================================

using Dates

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("\n================================================================================")
println("   GLASS_BOX SUBGRADE SHOWCASE: SURGICAL SUITE & SHIFT OPERATIONS (FULL TRACE)")
println("================================================================================")

# ------------------------------------------------------------------------------
# 1. ActiveLedger Initialization & Root Boundary Telemetry
# ------------------------------------------------------------------------------
ledger = ActiveLedger(:FY2026_Q4_SurgicalWing)

t_or_boot = record!(ledger;
                    source = :BoundaryGate,
                    operation = :register_universe,
                    signage = "U_OR = {OR_1 .. OR_6}",
                    note = "Registered 6 surgical suites for morning shift")

t_staff_boot = record!(ledger;
                       source = :BoundaryGate,
                       operation = :register_universe,
                       signage = "U_Staff = {DR_CHEN, DR_PATEL, DR_OKAFOR, RN_SILVA, RN_KIM, TECH_DIAZ}",
                       note = "Registered 6 on-duty perioperative personnel")

# ------------------------------------------------------------------------------
# 2. CivicSet: All 5 Representations, Multi-Universe Composite & ZFC Combinators
# ------------------------------------------------------------------------------
println("\n--- [SECTION 1] CIVIC SET THEORY, COMPOSITE SCOPE & ZFC COMBINATORS ---")

U_OR    = [:OR_1, :OR_2, :OR_3, :OR_4, :OR_5, :OR_6]
U_Staff = [:DR_CHEN, :DR_PATEL, :DR_OKAFOR, :RN_SILVA, :RN_KIM, :TECH_DIAZ]

cardiac_ors = BitCivicSet(U_OR, [:OR_1, :OR_2]; label="CardiacORs")
neuro_ors   = BitCivicSet(U_OR, [:OR_3, :OR_4]; label="NeuroORs")
alt_ors     = BitCivicSet(U_OR, [:OR_2, :OR_3, :OR_5]; label="AltRotationORs")

specialty_res = civic_union(cardiac_ors, neuro_ors; ledger=ledger, parents=[t_or_boot])
general_res   = civic_complement(specialty_res.value; ledger=ledger, parents=[specialty_res.token_id])
sym_diff_res  = civic_symdiff(specialty_res.value, alt_ors; ledger=ledger)

core_roles  = FiniteCivicSet([:Surgeon, :Anesthesiologist, :ScrubNurse]; label="CoreRoles")
shift_slots = FiniteCivicSet([:AM_Block, :PM_Block]; label="ShiftSlots")
all_ors_set = BitCivicSet(U_OR, U_OR; label="U_OR")
staff_set   = BitCivicSet(U_Staff, U_Staff; label="U_Staff")

# Zero-copy multi-universe shift bundle (Suites ∪ Personnel) + asymmetric narrowing
wing_scope  = CompositeCivicSet((all_ors_set, staff_set); label="SurgicalWingScope")
narrow_ors  = civic_intersect(wing_scope, specialty_res.value; ledger=ledger, parents=[specialty_res.token_id])

roster_grid = civic_product(core_roles, shift_slots; ledger=ledger)
pset_roles  = civic_powerset(core_roles; ledger=ledger)
pset_guard  = civic_powerset(all_ors_set; max_elements=4, ledger=ledger)

shift_ticks   = InfiniteGeneratorSet{Int}(t -> t >= 1, "ℕ_ticks")
hourly_ticks  = PredicateSet{Int}(t -> t % 4 == 0, "HourlyTicks")
active_window = BitCivicSet(collect(1:32), collect(1:32); label="ShiftWindow_8h")
hourly_check  = civic_intersect(active_window, hourly_ticks; ledger=ledger)

println("  • Specialty ORs (Cardiac ∪ Neuro): ", specialty_res.value, " -> ", collect(specialty_res.value))
println("  • General ORs (Complement U \\ S):  ", general_res.value, " -> ", collect(general_res.value))
println("  • Symmetric Difference (S △ Alt):  ", collect(sym_diff_res.value))
println("  • Multi-Universe Wing Scope:       ", wing_scope, " (Total entities = ", civic_cardinality(wing_scope), ")")
println("  • Narrowed Specialty ORs:          ", narrow_ors.value, " -> ", collect(narrow_ors.value))
println("  • Power Set 𝒫(CoreRoles):          ", pset_roles.value, " (2^3 subsets)")
println("  • Powerset Explosion Guard (|U|=6): ", pset_guard)
println("  • Hourly Audit Ticks in 8h Shift:  ", collect(hourly_check.value))

# ------------------------------------------------------------------------------
# 3. CivicFiber: All 6 Representations (Constant, Indexed, Dict, Derived, Piecewise, Restricted)
# ------------------------------------------------------------------------------
println("\n--- [SECTION 2] CIVIC FIBERS, PIECEWISE COPRODUCT & SCOPED RESTRICTIONS ---")

or_status_0 = ConstantFiber{Symbol, Symbol}(:NeedsSterilization; label="or_status")
st_res = promote_indexed(or_status_0, U_OR, :OR_1, :SterileReady; ledger=ledger, parents=[t_or_boot])
st_res = set_fiber(st_res.value, :OR_2, :SterileReady; ledger=ledger, parents=[st_res.token_id])
st_res = set_fiber(st_res.value, :OR_3, :SterileReady; ledger=ledger, parents=[st_res.token_id])
or_status = st_res.value

staff_role = IndexedFiber(U_Staff, [:Surgeon, :Anesthesiologist, :Anesthesiologist, :ScrubNurse, :ScrubNurse, :Tech]; label="staff_role")
role_rate  = DictFiber(Dict(:Surgeon => 450//1, :Anesthesiologist => 400//1, :ScrubNurse => 95//1), 55//1; label="role_rate")
staff_wage = compose_fibers(r -> role_rate(r), staff_role, Rational{Int}; label="staff_wage")
staff_card = pair_fibers(staff_role, staff_wage; label="staff_profile")

# Multi-universe PiecewiseFiber routing OR readiness & Staff roles through one unified fiber
wing_telemetry = PiecewiseFiber((or_status, staff_role); label="WingTelemetry")

cleared_or_set = civic_filter(r -> or_status(r) == :SterileReady, all_ors_set;
                              label="or_status(x) = SterileReady",
                              ledger=ledger, parents=[st_res.token_id])
restricted_status = restrict_fiber(or_status, cleared_or_set.value)

anest_target     = FiniteCivicSet([:Anesthesiologist]; label="{Anesthesiologist}")
active_roles_img = civic_image(staff_role, staff_set; ledger=ledger, parents=[t_staff_boot])
anest_preimage   = civic_preimage(staff_role, staff_set, anest_target; ledger=ledger, parents=[t_staff_boot])

println("  • Unified PiecewiseFiber:          ", wing_telemetry, " | OR_1 => ", wing_telemetry(:OR_1),
        ", DR_PATEL => ", wing_telemetry(:DR_PATEL))
println("  • RestrictedFiber Domain Check:    has(:OR_1) = ", has_fiber_key(restricted_status, :OR_1),
        " | has(:OR_4) = ", has_fiber_key(restricted_status, :OR_4))
println("  • Paired Staff Profile (DR_PATEL): ", staff_card(:DR_PATEL), " (\$/hr exact ℚ)")
println("  • Sterile ORs (civic_filter):      ", collect(cleared_or_set.value))
println("  • Pre-Image of :Anesthesiologist:  ", collect(anest_preimage.value))

# ------------------------------------------------------------------------------
# 4. First-Order Logic (FOL): Bijection, Unique Existence (∃!), Variadic Merge & Counterexamples
# ------------------------------------------------------------------------------
println("\n--- [SECTION 3] FIRST-ORDER LOGIC PROOFS, VARIADIC MERGE & COUNTEREXAMPLES ---")

case_to_or_law = bijective_formula(:assigned_or, :ActiveCases, :SterileORs)

c, doc = VarTerm(:c), VarTerm(:doc)
unique_anest_law = ForAllFormula(:c, :ActiveCases,
    ExistsUniqueFormula(:doc, :Anesthesiologists,
        EqualityAtom(FuncTerm(:lead_anest, c), doc)
    )
)

sterile_gate_law = ForAllFormula(:c, :ActiveCases,
    EqualityAtom(FuncTerm(:status, FuncTerm(:assigned_or, c)), ConstTerm(:SterileReady))
)

println("  • Law 1 Pretty-Print:              ", case_to_or_law)
println("  • Law 2 Pretty-Print:              ", unique_anest_law)
println("  • Law 3 Pretty-Print:              ", sterile_gate_law)
println("  • Law 3 Free Vars Introspection:   ", free_vars(sterile_gate_law))

# Scenario A: Valid Morning Schedule (3 cases -> OR_1, OR_2, OR_3; all SterileReady)
cases_am  = FiniteCivicSet([:CASE_101, :CASE_102, :CASE_103]; label="MorningCases")
assign_am = DictFiber(Dict(:CASE_101 => :OR_1, :CASE_102 => :OR_2, :CASE_103 => :OR_3); label="assigned_or_am")
anest_am  = DictFiber(Dict(:CASE_101 => :DR_PATEL, :CASE_102 => :DR_OKAFOR, :CASE_103 => :DR_PATEL); label="lead_anest_am")

env_am = (
    ActiveCases       = cases_am,
    SterileORs        = cleared_or_set.value,
    Anesthesiologists = anest_preimage.value,
    assigned_or       = assign_am,
    lead_anest        = anest_am,
    status            = or_status,
    SterileReady      = :SterileReady
)

res_bij   = evaluate_with_ledger(case_to_or_law, env_am; ledger=ledger, parents=[cleared_or_set.token_id], note="Bijective OR assignment verified")
res_anest = evaluate_with_ledger(unique_anest_law, env_am; ledger=ledger, parents=[anest_preimage.token_id], note="Unique anesthesiologist per case verified")
res_gate  = evaluate_with_ledger(sterile_gate_law, env_am; ledger=ledger, parents=[cleared_or_set.token_id], note="Morning sterile gate verified")

# Variadic 3-way combine_results merging all 3 morning proofs in one flat step
combined_am = combine_results(res_bij, res_anest, res_gate) do _, parent_ids
    spare_ors = length(cleared_or_set.value) - civic_cardinality(cases_am)
    if spare_ors == 0
        wid = record!(ledger; source=:CivicSet, operation=:trauma_reserve_check, status=:Warning,
                      parents=parent_ids, signage="|SterileORs \\ BookedORs| ≥ 1",
                      note="Zero spare sterile ORs remaining for emergency trauma")
        return Warning(:ScheduleCommitted, [:ZeroTraumaReserve], "All sterile ORs booked (0 trauma buffer)", wid)
    end
    return Valid(:ScheduleCommitted, parent_ids[1])
end

println("\n  • Morning Schedule Combined Outcome (Variadic 3-Way Merge):")
println("      ", combined_am)

# Scenario B: Invalid Emergency Add-On (:CASE_104 routed to :OR_4 which is still :NeedsSterilization!)
cases_pm  = FiniteCivicSet([:CASE_101, :CASE_104]; label="AfternoonAddOnCases")
assign_pm = DictFiber(Dict(:CASE_101 => :OR_1, :CASE_104 => :OR_4); label="assigned_or_pm")
env_pm    = merge(env_am, (ActiveCases = cases_pm, assigned_or = assign_pm))

res_pm_fail = evaluate_with_ledger(sterile_gate_law, env_pm; ledger=ledger,
                                   parents=[combined_am.token_id], code=:UnsterileSuiteViolation,
                                   note="Blocked surgical start")

println("\n  • Afternoon Add-On Outcome (Routed to Unsterile OR_4):")
println("      ", res_pm_fail)

# Scenario C: Double-Booking Collision (:CASE_101 & :CASE_104 both routed to :OR_1)
assign_double = DictFiber(Dict(:CASE_101 => :OR_1, :CASE_104 => :OR_1); label="assigned_or_double")
env_double    = merge(env_am, (ActiveCases = cases_pm, assigned_or = assign_double))

res_double_fail = evaluate_with_ledger(case_to_or_law, env_double; ledger=ledger,
                                       parents=[combined_am.token_id], code=:DoubleBookedSuiteViolation,
                                       note="Blocked double-booked OR schedule")

println("\n  • Double-Booking Collision Outcome (Multi-Variable Witness):")
println("      ", res_double_fail)

# ------------------------------------------------------------------------------
# 5. Forensic Causal DAG Audit, NDJSON Round-Trip & Causal Lineage Tree
# ------------------------------------------------------------------------------
println("\n--- [SECTION 4] FORENSIC CAUSAL DAG, NDJSON REPLAY & LINEAGE TREE ---")
println("  • DAG Structural Verification (Acyclic & Chronological): ", verify_dag(ledger))
replayed_ledger = import_ndjson(export_ndjson(ledger))
println("  • NDJSON Export -> Import Round-Trip Verified:          ", length(replayed_ledger.ordered_ids), " tokens")
println("  • Total Tokens Recorded:   ", length(ledger.ordered_ids),
        " | Warnings: ", length(tokens_by_status(ledger, :Warning)),
        " | Violations: ", length(tokens_by_status(ledger, :Violation)))

println("\n  • Full Causal Lineage Tree for Violation #$(Int(res_pm_fail.token_id)):")
println(lineage_trail(ledger, res_pm_fail.token_id, 2))

println("\n  • Pretty-Printed Tokens (Last 3 Audit Steps):")
for id in ledger.ordered_ids[end-2:end]
    show(stdout, MIME"text/plain"(), ledger.tokens[id])
    println("\n")
end
