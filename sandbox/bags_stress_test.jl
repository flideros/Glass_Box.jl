# ==============================================================================
# Glass_Box.jl — Phase 2: Structural Fill
# Benchmark: sandbox/bags_stress_test.jl
#
# Stress-tests CivicBag{T, M} at scale (10,000 SKUs), randomized distributive
# lattice & monoid identities, prime-factorization gcd/lcm equivalence, and
# 1,000-step Petri-net causal ledger chains.
# ==============================================================================

using Random
using Test
include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

println("==================================================================")
println("  Glass_Box.jl — Bags.jl Stress & Algebraic Law Benchmark")
println("==================================================================")

rng = Xoshiro(20270101)

# ------------------------------------------------------------------------------
# 1. High-Cardinality Sparse Bags (10,000 SKUs)
# ------------------------------------------------------------------------------
N_SKUS = 10_000
t0 = time()
pairs_a = [Symbol("SKU_", i) => rand(rng, 1:50) for i in 1:N_SKUS]
pairs_b = [Symbol("SKU_", i) => rand(rng, 0:50) for i in 1:N_SKUS]
bag_a = CivicBag(pairs_a; label="WarehouseA")
bag_b = CivicBag(pairs_b; label="WarehouseB")
t_build = round((time() - t0) * 1000; digits=2)

t1 = time()
b_sum = bag_a + bag_b
b_uni = bag_a ∪ bag_b
b_int = bag_a ∩ bag_b
b_dif = setdiff(bag_a, bag_b)
b_zer = setdiff(bag_a, bag_a)
total_units = bag_fold(_ -> 1, b_sum)
t_ops = round((time() - t1) * 1000; digits=2)

@test length(bag_a) == N_SKUS
@test isempty(b_zer)
@test length(support(b_zer)) == 0
@test total_units == cardinality(b_sum)
@test is_subbag(b_int, bag_a) && is_subbag(bag_a, b_uni)
println("[1/4] 10,000-SKU Bag Build ($(t_build) ms) & 5 Lattice/Fold Ops ($(t_ops) ms) — PASSED")

# ------------------------------------------------------------------------------
# 2. Randomized Algebraic & Lattice Laws (500 Trials, Mixed Int & Rational)
# ------------------------------------------------------------------------------
universe = [Symbol("item_", i) for i in 1:25]
eb_int = empty_bag(Symbol, Int)

function rand_bag(rng, univ; rational::Bool=false)
    pairs = Pair{Symbol, Any}[]
    for u in univ
        rand(rng) < 0.55 || continue
        v = rational ? (rand(rng, 0:8) // rand(rng, 1:4)) : rand(rng, 0:12)
        push!(pairs, u => v)
    end
    return rational ? CivicBag{Symbol, Rational{Int}}(pairs) : CivicBag{Symbol, Int}(pairs)
end

t2 = time()
for trial in 1:500
    use_rat = isodd(trial)
    A = rand_bag(rng, universe; rational=use_rat)
    B = rand_bag(rng, universe; rational=use_rat)
    C = rand_bag(rng, universe; rational=use_rat)

    # Commutative Monoid (+) & Hash Consistency
    @test (A + B) + C == A + (B + C)
    @test A + B == B + A
    @test hash(A + B) == hash(B + A)
    @test A + eb_int == A

    # Distributive Lattice (∪, ∩) & Absorption
    @test (A ∪ A) == A && (A ∩ A) == A
    @test (A ∪ B) == (B ∪ A) && (A ∩ B) == (B ∩ A)
    @test (A ∪ (A ∩ B)) == A
    @test (A ∩ (A ∪ B)) == A
    @test (A ∩ (B ∪ C)) == ((A ∩ B) ∪ (A ∩ C))
    @test (A ∪ (B ∩ C)) == ((A ∪ B) ∩ (A ∪ C))

    # Truncated Monus & Subbag Partial Order
    @test setdiff(A + B, B) == A
    @test isempty(setdiff(A, A))
    @test (is_subbag(A, B) && is_subbag(B, A)) == (A == B)
    @test isempty(setdiff(A, B)) == is_subbag(A, B)

    # Support Forgetful Functor Laws
    @test support(A + B) == civic_union(support(A), support(B)).value
    @test support(A ∩ B) == civic_intersect(support(A), support(B)).value
end
t_laws = round((time() - t2) * 1000; digits=2)
println("[2/4] 500 Randomized Monoid/Lattice/Monus Trials (Int & Rational) ($(t_laws) ms) — PASSED")

# ------------------------------------------------------------------------------
# 3. Prime Factorization Lattice Equivalence (500 Random Integer Pairs)
# ------------------------------------------------------------------------------
function prime_bag(n::Int)
    counts = Dict{Int, Int}()
    d = 2
    x = n
    while d * d <= x
        while x % d == 0
            counts[d] = get(counts, d, 0) + 1
            x ÷= d
        end
        d += 1
    end
    x > 1 && (counts[x] = get(counts, x, 0) + 1)
    return CivicBag(counts)
end

bag_value(B::CivicBag{Int, Int}) = prod(p^e for (p, e) in B.counts; init=1)

t3 = time()
for _ in 1:500
    a = rand(rng, 1:10_000)
    b = rand(rng, 1:10_000)
    ba = prime_bag(a)
    bb = prime_bag(b)
    @test bag_value(ba) == a
    @test bag_value(ba + bb) == a * b
    @test bag_value(ba ∪ bb) == lcm(a, b)
    @test bag_value(ba ∩ bb) == gcd(a, b)
    @test (ba + bb) == ((ba ∪ bb) + (ba ∩ bb)) # gcd(a,b) * lcm(a,b) == a * b
end
t_prime = round((time() - t3) * 1000; digits=2)
println("[3/4] 500 Prime-Factorization GCD/LCM Lattice Trials ($(t_prime) ms) — PASSED")

# ------------------------------------------------------------------------------
# 4. 1,000-Step Petri-Net Resource Transition Chain + Causal DAG & NDJSON
# ------------------------------------------------------------------------------
let
    ledger = ActiveLedger(:PetriStress)
    r0 = civic_bag([:clean_towel => 50, :coffee_pod => 50, :soap => 50]; ledger=ledger, label="ClosetInit")
    curr_bag = r0.value
    last_tok = r0.token_id

    t4 = time()
    for step in 1:1_000
        if isodd(step)
            pre = CivicBag([:clean_towel => 2, :coffee_pod => 1])
            post = CivicBag([:soiled_towel => 2])
        else
            pre = CivicBag([:soiled_towel => 2])
            post = CivicBag([:clean_towel => 2, :coffee_pod => 1])
        end
        res = fire_transition(curr_bag, pre, post; ledger=ledger, parents=[last_tok])
        @test res isa Valid
        curr_bag = res.value
        last_tok = res.token_id
    end
    @test curr_bag == r0.value
    @test verify_dag(ledger)
    ndjson_blob = export_ndjson(ledger)
    replayed = import_ndjson(ndjson_blob)
    @test length(replayed.tokens) == length(ledger.tokens)
    t_petri = round((time() - t4) * 1000; digits=2)
    println("[4/4] 1,000-Step Petri-Net Ledger Chain + DAG Verify + NDJSON Replay ($(t_petri) ms) — PASSED")
end
println("==================================================================")
