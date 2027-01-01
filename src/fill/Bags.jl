# ==============================================================================
# Glass_Box — Phase 2: Structural Fill
# Module: Bags.jl
#
# Purpose & Scope:
#   Provides semiring-valued multisets (`AbstractCivicBag{T, M}` and
#   `CivicBag{T, M}`) for the Glass_Box Symbolic Domain Kernel. Unifies
#   indistinguishable item counts, exact rational consumption rates, lattice
#   operations (sum, join, meet, truncated monus), bottleneck kit quotients,
#   and Petri-net resource transitions under one algebraic interface.
#
# Mathematical & Architectural Attribution:
#   • Multiset Theory (Wayne D. Blizard, 1989) & K-Subsets (Samuel Eilenberg, 1974):
#     Models a multiset B over carrier T as a pair (supp(B), m_B) where
#     supp(B) = {x ∈ T | m_B(x) > 0} is a canonical `FiniteCivicSet{T}` and
#     m_B : T -> M is a total multiplicity projection into an ordered additive
#     monoid / semiring M (such as ℤ≥0, ℚ≥0, or custom exact number types).
#   • Subgrade Integration (`CivicSet`, `CivicFiber`, `FOL`, `Provenance`):
#     Exposes `support(B)` as a `FiniteCivicSet{T}` and `multiplicity_fiber(B)`
#     as a total `BagMultiplicityFiber{T, M} <: AbstractCivicFiber{T, M}` so
#     `FOL.jl` quantifiers and terms inspect bag counts directly, while checked
#     transitions emit `CivicResult` tokens (`Valid` / `Violation`) to `ActiveLedger`.
#
# Generic Representations & Extension Points:
#   1. `AbstractCivicBag{T, M}`    [Abstract root; defines derived lattice/algebra]
#   2. `CivicBag{T, M}`            [Canonical sparse Dict{T, M} + FiniteCivicSet{T}]
#   3. `BagMultiplicityFiber{T,M}` [External total projection x ↦ m_B(x) (`0` outside)]
#   • Custom Bag Subtypes: Implement `support(B)`, `multiplicity(B, x)`,
#     `IsFinite(B)`, and `IsCountable(B)` to inherit all bag operations.
#   • Custom Number / Semiring Types `M`: Any type defining `zero`, `iszero`,
#     `+`, `-`, `*`, `==`, `hash`, and `<` works automatically as a multiplicity
#     or scalar (overload `_validate_multiplicity` for custom non-negativity).
#
# Architectural Design Invariants & Boundary Contracts:
#   1. Strict Zero-Multiplicity Eviction: Zero multiplicities (`0`, `0//1`, `-0.0`)
#      are evicted on construction and after every operation so `support(B)`
#      never retains ghost elements and `==` / `hash` remain strictly extensional.
#   2. Numeric Hygiene & Custom Scalar Promotion: Rejects `NaN` and negative
#      multiplicities (`m < zero(m)`), normalizes `-0.0` to `+0.0`, accumulates
#      duplicate positive input pairs, and infers scalar products via
#      `typeof(k * zero(M))` so non-`Number` custom scalars work seamlessly.
#   3. Pure Algebra vs. Proof-Gated Transitions: Pure operators (`+`, `∪`, `∩`,
#      `setdiff`, `*`, `is_subbag`, `max_kits`) remain side-effect-free, while
#      `civic_bag`, `bag_*`, and `fire_transition` enforce preconditions and
#      emit `ProvenanceToken`s with concrete deficit witnesses on `Violation`.
# References:
#   • Blizard, Wayne D. (1989). "Multiset Theory." Notre Dame Journal of Formal
#     Logic, 30(1), 36–66.
#   • Eilenberg, Samuel (1974). Automata, Languages, and Machines, Vol. A
#     (Chapter VI: K-Subsets & Semiring-Valued Series). Academic Press.
#   • Syropoulos, Apostolos (2001). "Mathematics of Multisets." In Multiset
#     Processing (LNCS 2235), pp. 347–358. Springer.
# ==============================================================================

"""
    AbstractCivicBag{T, M}

Abstract supertype for multisets (bags) over element carrier `T` with
multiplicity values in an ordered additive monoid / semiring `M`.

# Extension Points (Custom Bag Representations)
To implement `MyBag{T, M} <: AbstractCivicBag{T, M}`, define:
1. `support(B::MyBag)::AbstractCivicSet{T}` — strictly positive support `{x | m_B(x) > 0}`.
2. `multiplicity(B::MyBag, x)::M` — multiplicity of `x` (`zero(M)` if `x ∉ supp(B)` or `!(x isa T)`).
3. `IsFinite(B::MyBag)` and `IsCountable(B::MyBag)` — Holy Traits from `CivicSet.jl`.

# Extension Points (Custom Multiplicity Number / Semiring Types `M`)
Any custom number/semiring type `M` works automatically if it defines `zero(::Type{M})`,
`zero(m::M)`, `iszero(m)`, `+`, `-`, `*`, `==`, `hash`, and `<` (plus `fld` for `max_kits`).
Overload `_validate_multiplicity(m::MyCustomM)` for custom non-negativity rules.
"""
abstract type AbstractCivicBag{T, M} end

# ==============================================================================
# Validation & Sparse Canonicalization Helpers
# ==============================================================================

"""
    _validate_multiplicity(m) -> (ok::Bool, msg::String)

Extension hook validating non-negativity and numeric hygiene on multiplicities
and scalars `m` (rejecting `NaN` and `m < zero(m)`).
"""
function _validate_multiplicity(m)
    if m isa AbstractFloat && isnan(m)
        return false, "Multiplicity cannot be NaN"
    end
    if m < zero(m)
        return false, "Multiplicity must be non-negative (got $(m))"
    end
    return true, ""
end

_normalize_multiplicity(m) = (m isa AbstractFloat && iszero(m)) ? zero(m) : m

function _canonical_bag_dict(::Type{T}, ::Type{M}, pairs) where {T, M}
    counts = Dict{T, M}()
    for (k, v) in pairs
        mv = _normalize_multiplicity(convert(M, v))
        ok, msg = _validate_multiplicity(mv)
        ok || throw(ArgumentError(msg))
        if !iszero(mv)
            new_m = haskey(counts, k) ? _normalize_multiplicity(counts[k] + mv) : mv
            ok2, msg2 = _validate_multiplicity(new_m)
            ok2 || throw(ArgumentError(msg2))
            if !iszero(new_m)
                counts[k] = new_m
            else
                delete!(counts, k)
            end
        end
    end
    return counts
end

function _default_bag_label(counts::Dict{T, M}) where {T, M}
    isempty(counts) && return "∅_bag"
    ks = collect(keys(counts))
    try; sort!(ks); catch; end
    return "⦃" * join([string(k, "↦", counts[k]) for k in ks], ", ") * "⦄"
end

# ==============================================================================
# Concrete CivicBag{T, M} & External BagMultiplicityFiber{T, M}
# ==============================================================================

struct CivicBag{T, M} <: AbstractCivicBag{T, M}
    support::FiniteCivicSet{T}
    counts::Dict{T, M}
    label::String
end

function CivicBag(counts::Dict{T, M}; label::AbstractString = "") where {T, M}
    clean = _canonical_bag_dict(T, M, counts)
    supp = FiniteCivicSet(collect(keys(clean)); label = isempty(label) ? "" : "supp($(label))")
    lbl = isempty(label) ? _default_bag_label(clean) : String(label)
    return CivicBag{T, M}(supp, clean, lbl)
end

CivicBag{T, M}(pairs; label::AbstractString = "") where {T, M} =
    CivicBag(_canonical_bag_dict(T, M, pairs); label = label)

function CivicBag(items::AbstractVector{T}; label::AbstractString = "") where {T}
    if T <: Pair
        return CivicBag{fieldtype(T, 1), fieldtype(T, 2)}(items; label = label)
    end
    counts = Dict{T, Int}()
    for x in items
        counts[x] = get(counts, x, 0) + 1
    end
    return CivicBag(counts; label = label)
end

empty_bag(::Type{T}, ::Type{M} = Int; label::AbstractString = "") where {T, M} =
    CivicBag(Dict{T, M}(); label = label)

struct BagMultiplicityFiber{T, M, B<:AbstractCivicBag{T, M}} <: AbstractCivicFiber{T, M}
    bag::B
    label::String
end

BagMultiplicityFiber(B::AbstractCivicBag{T, M}; label::AbstractString = "") where {T, M} =
    BagMultiplicityFiber{T, M, typeof(B)}(B, isempty(label) ? "m($(B.label))" : String(label))

fiber_eval(f::BagMultiplicityFiber{T, M}, x::T) where {T, M} = multiplicity(f.bag, x)
(f::BagMultiplicityFiber{T, M})(x::T) where {T, M} = multiplicity(f.bag, x)

# ==============================================================================
# Core Interface, Holy Traits & Extensional Equality
# ==============================================================================

support(B::CivicBag) = B.support
multiplicity_fiber(B::AbstractCivicBag; label::AbstractString = "") = BagMultiplicityFiber(B; label = label)
multiplicity(B::CivicBag{T, M}, x) where {T, M} =
    (x isa T && haskey(B.counts, x)) ? B.counts[x] : zero(M)

Base.count(x, B::AbstractCivicBag) = multiplicity(B, x)
Base.in(x, B::AbstractCivicBag) = !iszero(multiplicity(B, x))
Base.isempty(B::AbstractCivicBag) = isempty(support(B))
Base.eltype(::Type{<:AbstractCivicBag{T, M}}) where {T, M} = T
Base.length(B::AbstractCivicBag) = length(support(B))

IsFinite(::Type{<:CivicBag}) = FiniteTrait()
IsFinite(::CivicBag) = FiniteTrait()
IsCountable(::Type{<:CivicBag}) = CountableTrait()
IsCountable(::CivicBag) = CountableTrait()

function cardinality(B::AbstractCivicBag{T, M}) where {T, M}
    acc = zero(M)
    for x in support(B)
        acc = acc + multiplicity(B, x)
    end
    return acc
end

function Base.:(==)(A::AbstractCivicBag, B::AbstractCivicBag)
    support(A) == support(B) || return false
    for x in support(A)
        multiplicity(A, x) == multiplicity(B, x) || return false
    end
    return true
end

function Base.hash(B::AbstractCivicBag, h::UInt)
    xor_acc = UInt(0)
    for x in support(B)
        xor_acc ⊻= hash((x, multiplicity(B, x)))
    end
    return hash(xor_acc, hash(:AbstractCivicBag, h))
end

Base.show(io::IO, B::CivicBag{T, M}) where {T, M} =
    print(io, "CivicBag{", T, ", ", M, "}(", _default_bag_label(B.counts), ")")

# ==============================================================================
# Provenance-Aware Constructor (`civic_bag`)
# ==============================================================================

function civic_bag(pairs_or_items; label::AbstractString = "",
                   ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[])
    try
        B = CivicBag(pairs_or_items; label = label)
        tok = record!(ledger; source = :CivicBag, operation = :civic_bag, parents = parents,
            status = :Valid, signage = B.label,
            note = "Constructed canonical multiset (|supp|=$(length(B)), card=$(cardinality(B)))")
        return Valid(B, tok)
    catch err
        msg = err isa ArgumentError ? err.msg : sprint(showerror, err)
        tok = record!(ledger; source = :CivicBag, operation = :civic_bag, parents = parents,
            status = :Violation, signage = "InvalidBag", note = msg)
        return Violation(:NegativeMultiplicity, msg, "m(x) >= 0", tok)
    end
end

# ==============================================================================
# Pure Multiset Algebra & Lattice Operations
# ==============================================================================

function _binary_bag_op(op, A::AbstractCivicBag{T, M1}, B::AbstractCivicBag{T, M2};
                        label::AbstractString = "") where {T, M1, M2}
    M = promote_type(M1, M2)
    counts = Dict{T, M}()
    for x in support(A)
        raw = op(convert(M, multiplicity(A, x)), convert(M, multiplicity(B, x)))
        val = _normalize_multiplicity(convert(M, raw))
        ok, msg = _validate_multiplicity(val)
        ok || throw(ArgumentError(msg))
        !iszero(val) && (counts[x] = val)
    end
    for x in support(B)
        x in support(A) && continue
        raw = op(zero(M), convert(M, multiplicity(B, x)))
        val = _normalize_multiplicity(convert(M, raw))
        ok, msg = _validate_multiplicity(val)
        ok || throw(ArgumentError(msg))
        !iszero(val) && (counts[x] = val)
    end
    return CivicBag(counts; label = label)
end

Base.:+(A::AbstractCivicBag, B::AbstractCivicBag) = _binary_bag_op(+, A, B)
Base.union(A::AbstractCivicBag, B::AbstractCivicBag) = _binary_bag_op(max, A, B)
Base.intersect(A::AbstractCivicBag, B::AbstractCivicBag) = _binary_bag_op(min, A, B)
Base.setdiff(A::AbstractCivicBag, B::AbstractCivicBag) =
    _binary_bag_op((a, b) -> a > b ? (a - b) : zero(a), A, B)

function Base.:*(k, B::AbstractCivicBag{T, M}) where {T, M}
    ok, msg = _validate_multiplicity(k)
    ok || throw(ArgumentError(msg))
    R = typeof(k * zero(M))
    iszero(k) && return empty_bag(T, R)
    counts = Dict{T, R}()
    for x in support(B)
        val = _normalize_multiplicity(k * multiplicity(B, x))
        ok2, msg2 = _validate_multiplicity(val)
        ok2 || throw(ArgumentError(msg2))
        !iszero(val) && (counts[x] = val)
    end
    return CivicBag(counts)
end

function Base.:*(B::AbstractCivicBag{T, M}, k) where {T, M}
    ok, msg = _validate_multiplicity(k)
    ok || throw(ArgumentError(msg))
    R = typeof(zero(M) * k)
    iszero(k) && return empty_bag(T, R)
    counts = Dict{T, R}()
    for x in support(B)
        val = _normalize_multiplicity(multiplicity(B, x) * k)
        ok2, msg2 = _validate_multiplicity(val)
        ok2 || throw(ArgumentError(msg2))
        !iszero(val) && (counts[x] = val)
    end
    return CivicBag(counts)
end

function is_subbag(A::AbstractCivicBag, B::AbstractCivicBag)::Bool
    for x in support(A)
        multiplicity(A, x) <= multiplicity(B, x) || return false
    end
    return true
end

function bag_fold(f, B::AbstractCivicBag{T, M}; op = +, init = zero(M)) where {T, M}
    acc = init
    for x in support(B)
        acc = op(acc, multiplicity(B, x) * f(x))
    end
    return acc
end

function filter_bag(p, B::AbstractCivicBag{T, M}; label::AbstractString = "") where {T, M}
    counts = Dict{T, M}()
    for x in support(B)
        p(x) && (counts[x] = multiplicity(B, x))
    end
    return CivicBag(counts; label = label)
end

function max_kits(stock::AbstractCivicBag{T, MS}, recipe::AbstractCivicBag{T, MR}) where {T, MS, MR}
    isempty(recipe) && throw(ArgumentError("Cannot compute max_kits for an empty recipe bag"))
    best = nothing
    for x in support(recipe)
        req = multiplicity(recipe, x)
        avail = multiplicity(stock, x)
        q = applicable(fld, avail, req) ? fld(avail, req) : (avail / req)
        best = best === nothing ? q : min(best, q)
    end
    return best
end

# ==============================================================================
# Provenance-Tracked Multiset Combinators & Petri Transitions
# ==============================================================================

function _record_bag_op(op_sym::Symbol, sym_str::String, A::AbstractCivicBag, B::AbstractCivicBag,
                        res::CivicBag; ledger::AbstractLedger, parents::Vector{UInt64},
                        note::AbstractString = "")
    tok = record!(ledger; source = :CivicBag, operation = op_sym, parents = parents, status = :Valid,
        signage = "($(A.label)) $(sym_str) ($(B.label)) = $(res.label)",
        note = isempty(note) ? "Multiset $(op_sym) (card=$(cardinality(res)))" : String(note))
    return Valid(res, tok)
end

bag_sum(A::AbstractCivicBag, B::AbstractCivicBag; label::AbstractString = "",
        ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[], note::AbstractString = "") =
    _record_bag_op(:bag_sum, "+", A, B, _binary_bag_op(+, A, B; label = label);
                   ledger = ledger, parents = parents, note = note)

bag_union(A::AbstractCivicBag, B::AbstractCivicBag; label::AbstractString = "",
          ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[], note::AbstractString = "") =
    _record_bag_op(:bag_union, "∪", A, B, _binary_bag_op(max, A, B; label = label);
                   ledger = ledger, parents = parents, note = note)

bag_intersect(A::AbstractCivicBag, B::AbstractCivicBag; label::AbstractString = "",
              ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[], note::AbstractString = "") =
    _record_bag_op(:bag_intersect, "∩", A, B, _binary_bag_op(min, A, B; label = label);
                   ledger = ledger, parents = parents, note = note)

bag_diff(A::AbstractCivicBag, B::AbstractCivicBag; label::AbstractString = "",
         ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[], note::AbstractString = "") =
    _record_bag_op(:bag_diff, "\\", A, B,
                   _binary_bag_op((a, b) -> a > b ? (a - b) : zero(a), A, B; label = label);
                   ledger = ledger, parents = parents, note = note)

function bag_scale(k, B::AbstractCivicBag; label::AbstractString = "",
                   ledger::AbstractLedger = NullLedger(), parents::Vector{UInt64} = UInt64[], note::AbstractString = "")
    ok, msg = _validate_multiplicity(k)
    if !ok
        tok = record!(ledger; source = :CivicBag, operation = :bag_scale, parents = parents,
            status = :Violation, signage = "$(k) * ($(B.label))", note = msg)
        return Violation(:NegativeScalar, msg, "k >= 0", tok)
    end
    scaled = k * B
    res = isempty(label) ? scaled : CivicBag(scaled.counts; label = label)
    tok = record!(ledger; source = :CivicBag, operation = :bag_scale, parents = parents, status = :Valid,
        signage = "$(k) * ($(B.label)) = $(res.label)",
        note = isempty(note) ? "Scaled multiset by $(k)" : String(note))
    return Valid(res, tok)
end

function fire_transition(stock::AbstractCivicBag, pre::AbstractCivicBag, post::AbstractCivicBag;
                         label::AbstractString = "", ledger::AbstractLedger = NullLedger(),
                         parents::Vector{UInt64} = UInt64[], note::AbstractString = "")
    req_keys = collect(support(pre))
    try; sort!(req_keys); catch; end
    for x in req_keys
        req = multiplicity(pre, x)
        avail = multiplicity(stock, x)
        if avail < req
            msg = "Insufficient resource '$(x)': required $(req), available $(avail)"
            tok = record!(ledger; source = :CivicBag, operation = :fire_transition, parents = parents,
                          status = :Violation, signage = "fire($(pre.label) -> $(post.label)) on $(stock.label)", note = msg)
            return Violation(:InsufficientBagResource, msg, "pre ⊑ stock", tok)
        end
    end
    next_bag = setdiff(stock, pre) + post
    res = isempty(label) ? next_bag : CivicBag(next_bag.counts; label = label)
    tok = record!(ledger; source = :CivicBag, operation = :fire_transition, parents = parents, status = :Valid,
                  signage = "($(stock.label) \\ $(pre.label)) + $(post.label) = $(res.label)",
                  note = isempty(note) ? "Fired resource transition" : String(note))
    return Valid(res, tok)
end

# ==============================================================================
# Exports
# ==============================================================================

export AbstractCivicBag, CivicBag, BagMultiplicityFiber,
       empty_bag, civic_bag, support, multiplicity_fiber, multiplicity,
       cardinality, is_subbag, bag_fold, filter_bag, max_kits,
       bag_sum, bag_union, bag_intersect, bag_diff, bag_scale, fire_transition
