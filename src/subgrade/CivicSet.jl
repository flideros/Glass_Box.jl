# ==============================================================================
# Glass_Box — Phase 1: Subgrade
# Module: CivicSet.jl
#
# Purpose & Scope:
#   Provides the foundational ZFC set-theoretic substrate for the Glass_Box
#   Symbolic Domain Kernel. Unifies extensional finite collections, hardware-
#   aligned epoch bitmasks, intensional characteristic predicates, countably
#   infinite symbolic generators, and zero-copy child-pointer bundles under one
#   uniform algebraic membership contract (x ∈ S).
#
# Mathematical & Architectural Attribution:
#   • Zermelo-Fraenkel Set Theory (ZFC) & Naive Set Theory (Paul Halmos, 1960):
#     Models extensionality (A = B ⇔ A ⊆ B ∧ B ⊆ A), comprehension
#     ({x ∈ A | P(x)}), power sets 𝒫(A), Cartesian products A × B, direct images
#     f(A), pre-images f⁻¹(B), and asymmetric multi-universe composition.
#   • Holy Traits & Decoupled Algebraic Types (Tim Holy / Julia Dispatch):
#     `AbstractCivicSet{T}` intentionally does NOT subtype `Base.AbstractSet{T}`,
#     preventing accidental infinite loops on intensional or infinite sets.
#     Operations route at compile time via `IsFinite` (`FiniteTrait` = guaranteed
#     enumerable-finite vs. `InfiniteTrait` = symbolic / non-enumerable) and
#     `IsCountable` (`CountableTrait` vs. `UncountableTrait`).
#
# Five Generic Set Representations & Practical Scaling Envelopes:
#   1. FiniteCivicSet{T}           [0 to ~250 items | hash-backed Set{T}]
#   2. BitCivicSet{T}              [~250 to 10,000,000+ items | 1 bit/item]
#   3. PredicateSet{T, F}          [0 to ∞ items | 0 bytes storage]
#   4. InfiniteGeneratorSet{T, G}  [Countably infinite ℵ₀ | 0 bytes storage]
#   5. CompositeCivicSet{C}        [2 to ~24 child sets | zero-copy pointers]
#
# Architectural Design Invariants & Boundary Contracts:
#   1. Unified Extensional Equality (`==` & `hash`): All finite `AbstractCivicSet`
#      representations compare equal iff they contain the exact same mathematical
#      elements (`civic_equal`), regardless of representation or carrier ordering.
#   2. Strict `{T}` Domain Safety by Default: Homogeneous combinators (`∪`, `∩`,
#      `\`, `△`) enforce shared `{T}` between distinct concrete types (`Int` vs.
#      `String`), while asymmetric overloads allow `CompositeCivicSet` (`Any`)
#      to narrow cleanly against typed carrier sets (`Composite ∩ BitCivicSet{T}`).
#   3. Decidability & Hard Bit-Shift Guards: `civic_powerset` enforces both a
#      caller-configurable `max_elements` policy (`Violation(:PowersetExplosionGuard)`)
#      and a hard `MAX_POWERSET_BITS = Sys.WORD_SIZE - 2` ceiling against `1 << n`
#      integer overflow.
#   4. Operation-Boundary Provenance: All algebraic combinators emit a single
#      `ProvenanceToken` with frozen signage and self-identifying operand labels.
# ==============================================================================

export AbstractCivicSet,
       FiniteTrait,
       InfiniteTrait,
       CountableTrait,
       UncountableTrait,
       IsFinite,
       IsCountable,
       FiniteCivicSet,
       BitCivicSet,
       PredicateSet,
       InfiniteGeneratorSet,
       CompositeCivicSet,
       civic_isempty,
       civic_cardinality,
       civic_issubset,
       civic_ispropersubset,
       civic_isdisjoint,
       civic_equal,
       civic_complement,
       civic_intersect,
       civic_union,
       civic_setdiff,
       civic_symdiff,
       civic_product,
       civic_powerset,
       civic_image,
       civic_preimage,
       civic_filter

# ------------------------------------------------------------------------------
# Abstract Root & Compile-Time Holy Traits
# ------------------------------------------------------------------------------

abstract type AbstractCivicSet{T} end

struct FiniteTrait end
struct InfiniteTrait end

struct CountableTrait end
struct UncountableTrait end

IsFinite(::Type{<:AbstractCivicSet}) = InfiniteTrait()

IsCountable(::Type{<:AbstractCivicSet}) = UncountableTrait()
IsCountable(::Type{S}) where {S<:AbstractCivicSet} =
    IsFinite(S) isa FiniteTrait ? CountableTrait() : UncountableTrait()

Base.in(x, s::AbstractCivicSet{T}) where T =
    (x isa T) ? error("$(typeof(s)) must implement Base.in(x::T, s)") : false

_set_label(::T) where {E, T<:AbstractCivicSet{E}} = "$(nameof(T)){$E}"

function _operand_name(s::AbstractCivicSet)::String
    if hasfield(typeof(s), :label) && !isempty(s.label)
        return s.label
    end
    short_id = string(objectid(s), base=16)
    tag = length(short_id) > 6 ? short_id[end-5:end] : short_id
    return "$(nameof(typeof(s)))#$tag"
end

# ------------------------------------------------------------------------------
# Five Generic Set Representations (FiniteCivicSet & BitCivicSet)
# ------------------------------------------------------------------------------

struct FiniteCivicSet{T} <: AbstractCivicSet{T}
    items::Set{T}
    label::String
end

FiniteCivicSet(itr; label::String = "") = FiniteCivicSet(Set(itr), label)
FiniteCivicSet{T}(items::Set{T}; label::String = "") where T = FiniteCivicSet{T}(copy(items), label)
FiniteCivicSet{T}(itr; label::String = "") where T = FiniteCivicSet{T}(Set{T}(itr), label)
FiniteCivicSet{T}(; label::String = "") where T = FiniteCivicSet{T}(Set{T}(), label)

IsFinite(::Type{<:FiniteCivicSet}) = FiniteTrait()
Base.eltype(::Type{FiniteCivicSet{T}}) where T = T

@inline Base.in(x::T, s::FiniteCivicSet{T}) where T = x in s.items
Base.length(s::FiniteCivicSet) = length(s.items)
Base.iterate(s::FiniteCivicSet, state...) = iterate(s.items, state...)

struct BitCivicSet{T} <: AbstractCivicSet{T}
    universe::Vector{T}
    index_map::Dict{T, Int}
    mask::BitSet
    label::String

    function BitCivicSet{T}(universe::Vector{T}, index_map::Dict{T, Int}, mask::BitSet, label::String = "") where T
        allunique(universe) || throw(ArgumentError("Carrier universe U must contain unique elements"))
        length(index_map) == length(universe) ||
            throw(ArgumentError("index_map length must match carrier universe length"))
        for (i, u) in enumerate(universe)
            get(index_map, u, 0) == i ||
                throw(ArgumentError("index_map invariant violated for carrier element $u at index $i"))
        end
        isempty(mask) || maximum(mask) <= length(universe) ||
            throw(BoundsError("BitSet mask index exceeds carrier universe size"))
        new{T}(copy(universe), copy(index_map), copy(mask), label)
    end

    global function _unchecked_bitcivicset(universe::Vector{T}, index_map::Dict{T, Int}, mask::BitSet, label::String = "") where T
        new{T}(universe, index_map, mask, label)
    end
end

function BitCivicSet(universe::Vector{T}, initial_elements = T[]; label::String = "") where T
    u_copy = copy(universe)
    idx_map = Dict{T, Int}(u => i for (i, u) in enumerate(u_copy))
    mask = BitSet()
    for el in initial_elements
        haskey(idx_map, el) || throw(KeyError("Element $el is not in carrier universe U"))
        push!(mask, idx_map[el])
    end
    return _unchecked_bitcivicset(u_copy, idx_map, mask, label)
end

IsFinite(::Type{<:BitCivicSet}) = FiniteTrait()
Base.eltype(::Type{BitCivicSet{T}}) where T = T

@inline function Base.in(x::T, s::BitCivicSet{T}) where T
    idx = get(s.index_map, x, 0)
    return idx != 0 && (idx in s.mask)
end

Base.length(s::BitCivicSet) = length(s.mask)
Base.iterate(s::BitCivicSet, state...) = begin
    res = iterate(s.mask, state...)
    res === nothing && return nothing
    idx, next_state = res
    return (s.universe[idx], next_state)
end

struct PredicateSet{T, F} <: AbstractCivicSet{T}
    pred::F
    label::String
end

PredicateSet{T}(pred::F, label::String = "P(x)") where {T, F} = PredicateSet{T, F}(pred, label)
IsFinite(::Type{<:PredicateSet}) = InfiniteTrait()

@inline Base.in(x::T, s::PredicateSet{T}) where T = s.pred(x)::Bool

struct InfiniteGeneratorSet{T, G} <: AbstractCivicSet{T}
    membership_pred::G
    label::String
end

InfiniteGeneratorSet{T}(pred::G, label::String = "G") where {T, G} = InfiniteGeneratorSet{T, G}(pred, label)
IsFinite(::Type{<:InfiniteGeneratorSet}) = InfiniteTrait()
IsCountable(::Type{<:InfiniteGeneratorSet}) = CountableTrait()

@inline Base.in(x::T, s::InfiniteGeneratorSet{T}) where T = s.membership_pred(x)::Bool

struct CompositeCivicSet{C<:Tuple} <: AbstractCivicSet{Any}
    children::C
    label::String
end

function CompositeCivicSet(children::Tuple; label::String = "")
    all(c -> c isa AbstractCivicSet, children) ||
        throw(ArgumentError("All children of CompositeCivicSet must subtype AbstractCivicSet"))
    flat = Tuple(Iterators.flatten(c isa CompositeCivicSet ? c.children : (c,) for c in children))
    return CompositeCivicSet{typeof(flat)}(flat, label)
end

CompositeCivicSet(itr; label::String = "") = CompositeCivicSet(Tuple(itr); label=label)

IsFinite(::Type{CompositeCivicSet{C}}) where C =
    all(T -> IsFinite(T) isa FiniteTrait, fieldtypes(C)) ? FiniteTrait() : InfiniteTrait()

IsCountable(::Type{CompositeCivicSet{C}}) where C =
    all(T -> IsCountable(T) isa CountableTrait, fieldtypes(C)) ? CountableTrait() : UncountableTrait()

@inline Base.in(x, s::CompositeCivicSet) = any(c -> x ∈ c, s.children)

function _materialized_unique(s::CompositeCivicSet)
    IsFinite(typeof(s)) isa FiniteTrait ||
        error("Cannot enumerate infinite CompositeCivicSet")
    seen = Set{Any}()
    ordered = Any[]
    for c in s.children
        for x in c
            if !(x in seen)
                push!(seen, x)
                push!(ordered, x)
            end
        end
    end
    return ordered
end

Base.length(s::CompositeCivicSet) = length(_materialized_unique(s))

function Base.iterate(s::CompositeCivicSet)
    vec = _materialized_unique(s)
    isempty(vec) && return nothing
    return (vec[1], (vec, 2))
end

function Base.iterate(::CompositeCivicSet, state::Tuple{Vector{Any}, Int})
    vec, idx = state
    idx > length(vec) && return nothing
    return (vec[idx], (vec, idx + 1))
end

_with_label(s::FiniteCivicSet{T}, lbl::String) where T = FiniteCivicSet{T}(s.items, lbl)
_with_label(s::BitCivicSet{T}, lbl::String) where T    = _unchecked_bitcivicset(s.universe, s.index_map, s.mask, lbl)
_with_label(s::PredicateSet{T}, lbl::String) where T   = PredicateSet{T}(s.pred, lbl)
_with_label(s::AbstractCivicSet, ::String)             = s

# ------------------------------------------------------------------------------
# Cardinality Predicates, Set Relations & Unified Extensional Equality
# ------------------------------------------------------------------------------

_compatible_set_types(::Type{T}, ::Type{T}) where T = true
_compatible_set_types(::Type{Any}, ::Type{Any})   = true
_compatible_set_types(::Type{Any}, ::Type{<:Any})   = true
_compatible_set_types(::Type{<:Any}, ::Type{Any})   = true
_compatible_set_types(::Type, ::Type)               = false

function _assert_compatible_domains(::Type{T1}, ::Type{T2}, op::Symbol) where {T1, T2}
    _compatible_set_types(T1, T2) || throw(MethodError(op, (T1, T2)))
end

function Base.:(==)(a::S1, b::S2) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}}
    _compatible_set_types(T1, T2) || return false
    if IsFinite(S1) isa FiniteTrait && IsFinite(S2) isa FiniteTrait
        return civic_equal(a, b)
    end
    return a === b
end

function Base.hash(a::S, h::UInt) where {S<:AbstractCivicSet}
    if IsFinite(S) isa FiniteTrait
        return hash(Set{Any}(a), hash(:AbstractCivicSet, h))
    end
    return objectid(a) ⊻ h
end

civic_isempty(A::S) where {S<:AbstractCivicSet} = _civic_isempty(IsFinite(S), A)
_civic_isempty(::FiniteTrait, A)   = length(A) == 0
_civic_isempty(::InfiniteTrait, A) = error("Cannot determine emptiness of infinite set $(typeof(A))")

function civic_cardinality(A::S) where {S<:AbstractCivicSet}
    if IsFinite(S) isa FiniteTrait
        return length(A)
    elseif IsCountable(S) isa CountableTrait
        return :CountablyInfinite
    else
        return :Uncountable
    end
end

civic_issubset(A::S1, B::S2) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}} = begin
    _assert_compatible_domains(T1, T2, :civic_issubset)
    _civic_issubset(IsFinite(S1), A, B)
end

_civic_issubset(::FiniteTrait, A, B)   = all(x -> x ∈ B, A)
_civic_issubset(::InfiniteTrait, A, B) = error("Cannot exhaustively verify A ⊆ B when left-hand set A is infinite")

function civic_ispropersubset(A::S1, B::S2) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}}
    _assert_compatible_domains(T1, T2, :civic_ispropersubset)
    IsFinite(S1) isa FiniteTrait || error("Cannot exhaustively verify A ⊂ B when left-hand set A is infinite")
    civic_issubset(A, B) || return false
    return IsFinite(S2) isa FiniteTrait ? (length(A) < length(B)) : true
end

civic_isdisjoint(A::S1, B::S2) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}} = begin
    _assert_compatible_domains(T1, T2, :civic_isdisjoint)
    _civic_isdisjoint(IsFinite(S1), IsFinite(S2), A, B)
end

_civic_isdisjoint(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::BitCivicSet{T}) where T =
    (A.universe === B.universe || A.universe == B.universe) ? isempty(intersect(A.mask, B.mask)) : all(x -> !(x ∈ B), A)
_civic_isdisjoint(::FiniteTrait, ::FiniteTrait, A, B) = all(x -> !(x ∈ B), A)
_civic_isdisjoint(::FiniteTrait, _, A, B)             = all(x -> !(x ∈ B), A)
_civic_isdisjoint(_, ::FiniteTrait, A, B)             = all(x -> !(x ∈ A), B)
_civic_isdisjoint(::InfiniteTrait, ::InfiniteTrait, A, B) =
    error("Cannot exhaustively verify disjointness between two infinite sets")

civic_equal(A::S1, B::S2) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}} = begin
    _assert_compatible_domains(T1, T2, :civic_equal)
    _civic_equal(IsFinite(S1), IsFinite(S2), A, B)
end

_civic_equal(::FiniteTrait, ::FiniteTrait, A, B) = length(A) == length(B) && civic_issubset(A, B)
_civic_equal(_, _, A, B) = error("Set equality requires both operands to be finite")

# ------------------------------------------------------------------------------
# Trait-Dispatched Algebraic Combinators (Complement, ∩, ∪, \, △)
# ------------------------------------------------------------------------------

function civic_complement(
    A::PredicateSet{T};
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where T
    na = _operand_name(A)
    res = PredicateSet{T}(x -> !A.pred(x), "¬($na)")
    tid = record!(ledger; source=:CivicSet, operation=:complement, parents=parents,
                  signage="U \\ {$na}", note="Symbolic predicate complement of $na")
    return Valid(res, tid)
end

function civic_complement(
    A::BitCivicSet{T};
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where T
    na = _operand_name(A)
    full_mask = BitSet(1:length(A.universe))
    comp_mask = setdiff(full_mask, A.mask)
    res = _unchecked_bitcivicset(A.universe, A.index_map, comp_mask, "U \\ $na")
    tid = record!(ledger; source=:CivicSet, operation=:complement, parents=parents,
                  signage="U \\ $na", note="BitCivicSet complement of $na ($(length(res)) items)")
    return Valid(res, tid)
end

function civic_complement(
    A::AbstractCivicSet,
    U::AbstractCivicSet;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
)
    return civic_setdiff(U, A; ledger=ledger, parents=parents)
end

function civic_intersect(
    A::S1,
    B::S2;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S1<:AbstractCivicSet{T}, S2<:AbstractCivicSet{T}}
    na, nb = _operand_name(A), _operand_name(B)
    res = _with_label(_intersect_impl(IsFinite(S1), IsFinite(S2), A, B), "($na ∩ $nb)")
    tid = record!(ledger; source=:CivicSet, operation=:intersect, parents=parents,
                  signage="$na ∩ $nb", note="Intersection of $na and $nb ($(_set_label(res)))")
    return Valid(res, tid)
end

function _intersect_impl(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::BitCivicSet{T}) where T
    if A.universe === B.universe || A.universe == B.universe
        return _unchecked_bitcivicset(A.universe, A.index_map, intersect(A.mask, B.mask))
    end
    return FiniteCivicSet{T}(Set{T}(x for x in A if x ∈ B))
end

_intersect_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{T}(Set{T}(x for x in A if x ∈ B))

function _intersect_impl(::FiniteTrait, ::InfiniteTrait, A::BitCivicSet{T}, B) where T
    new_mask = BitSet(idx for idx in A.mask if A.universe[idx] ∈ B)
    return _unchecked_bitcivicset(A.universe, A.index_map, new_mask)
end

_intersect_impl(::FiniteTrait, ::InfiniteTrait, A::AbstractCivicSet{T}, B) where T =
    FiniteCivicSet{T}(Set{T}(x for x in A if x ∈ B))

_intersect_impl(::InfiniteTrait, ::FiniteTrait, A, B) =
    _intersect_impl(FiniteTrait(), InfiniteTrait(), B, A)

_intersect_impl(::InfiniteTrait, ::InfiniteTrait, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    PredicateSet{T}(x -> (x ∈ A) && (x ∈ B), "(A ∧ B)")

function civic_union(
    A::S1,
    B::S2;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S1<:AbstractCivicSet{T}, S2<:AbstractCivicSet{T}}
    na, nb = _operand_name(A), _operand_name(B)
    res = _with_label(_union_impl(IsFinite(S1), IsFinite(S2), A, B), "($na ∪ $nb)")
    tid = record!(ledger; source=:CivicSet, operation=:union, parents=parents,
                  signage="$na ∪ $nb", note="Union of $na and $nb ($(_set_label(res)))")
    return Valid(res, tid)
end

function _union_impl(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::BitCivicSet{T}) where T
    if A.universe === B.universe || A.universe == B.universe
        return _unchecked_bitcivicset(A.universe, A.index_map, union(A.mask, B.mask))
    end
    return FiniteCivicSet{T}(union(Set{T}(A), Set{T}(B)))
end

_union_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{T}(union(Set{T}(A), Set{T}(B)))

_union_impl(_, _, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    PredicateSet{T}(x -> (x ∈ A) || (x ∈ B), "(A ∨ B)")

function civic_setdiff(
    A::S1,
    B::S2;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S1<:AbstractCivicSet{T}, S2<:AbstractCivicSet{T}}
    na, nb = _operand_name(A), _operand_name(B)
    res = _with_label(_setdiff_impl(IsFinite(S1), IsFinite(S2), A, B), "($na \\ $nb)")
    tid = record!(ledger; source=:CivicSet, operation=:setdiff, parents=parents,
                  signage="$na \\ $nb", note="Difference $na \\ $nb ($(_set_label(res)))")
    return Valid(res, tid)
end

function _setdiff_impl(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::BitCivicSet{T}) where T
    if A.universe === B.universe || A.universe == B.universe
        return _unchecked_bitcivicset(A.universe, A.index_map, setdiff(A.mask, B.mask))
    end
    return FiniteCivicSet{T}(Set{T}(x for x in A if !(x ∈ B)))
end

_setdiff_impl(::FiniteTrait, ::Any, A::BitCivicSet{T}, B) where T =
    _unchecked_bitcivicset(A.universe, A.index_map, BitSet(idx for idx in A.mask if !(A.universe[idx] ∈ B)))

_setdiff_impl(::FiniteTrait, ::Any, A::AbstractCivicSet{T}, B) where T =
    FiniteCivicSet{T}(Set{T}(x for x in A if !(x ∈ B)))

_setdiff_impl(::InfiniteTrait, ::Any, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    PredicateSet{T}(x -> (x ∈ A) && !(x ∈ B), "(A ∧ ¬B)")

function civic_symdiff(
    A::S1,
    B::S2;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S1<:AbstractCivicSet{T}, S2<:AbstractCivicSet{T}}
    na, nb = _operand_name(A), _operand_name(B)
    res = _with_label(_symdiff_impl(IsFinite(S1), IsFinite(S2), A, B), "($na △ $nb)")
    tid = record!(ledger; source=:CivicSet, operation=:symdiff, parents=parents,
                  signage="$na △ $nb", note="Symmetric difference $na △ $nb ($(_set_label(res)))")
    return Valid(res, tid)
end

function _symdiff_impl(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::BitCivicSet{T}) where T
    if A.universe === B.universe || A.universe == B.universe
        return _unchecked_bitcivicset(A.universe, A.index_map, symdiff(A.mask, B.mask))
    end
    return FiniteCivicSet{T}(symdiff(Set{T}(A), Set{T}(B)))
end

_symdiff_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{T}(symdiff(Set{T}(A), Set{T}(B)))

_symdiff_impl(_, _, A::AbstractCivicSet{T}, B::AbstractCivicSet{T}) where T =
    PredicateSet{T}(x -> (x ∈ A) ⊻ (x ∈ B), "(A ⊻ B)")

# ------------------------------------------------------------------------------
# CompositeCivicSet <-> Typed AbstractCivicSet{T} Asymmetric Interoperability
# ------------------------------------------------------------------------------

_intersect_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::BitCivicSet{T}) where T =
    _unchecked_bitcivicset(B.universe, B.index_map, BitSet(idx for idx in B.mask if B.universe[idx] ∈ A))
_intersect_impl(::FiniteTrait, ::FiniteTrait, A::BitCivicSet{T}, B::CompositeCivicSet) where T =
    _intersect_impl(FiniteTrait(), FiniteTrait(), B, A)
_intersect_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{T}(Set{T}(x for x in B if x ∈ A))
_intersect_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _intersect_impl(FiniteTrait(), FiniteTrait(), B, A)
_intersect_impl(::InfiniteTrait, ::InfiniteTrait, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    PredicateSet{Any}(x -> (x ∈ A) && (x ∈ B), "(A ∧ B)")
_intersect_impl(::InfiniteTrait, ::InfiniteTrait, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _intersect_impl(InfiniteTrait(), InfiniteTrait(), B, A)

_union_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{Any}(union(Set{Any}(A), Set{Any}(B)))
_union_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _union_impl(FiniteTrait(), FiniteTrait(), B, A)
_union_impl(_, _, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    PredicateSet{Any}(x -> (x ∈ A) || (x ∈ B), "(A ∨ B)")
_union_impl(_, _, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _union_impl(InfiniteTrait(), InfiniteTrait(), B, A)

_setdiff_impl(::FiniteTrait, ::Any, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{Any}(Set{Any}(x for x in A if !(x ∈ B)))
_setdiff_impl(::FiniteTrait, ::Any, A::BitCivicSet{T}, B::CompositeCivicSet) where T =
    _unchecked_bitcivicset(A.universe, A.index_map, BitSet(idx for idx in A.mask if !(A.universe[idx] ∈ B)))
_setdiff_impl(::FiniteTrait, ::Any, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    FiniteCivicSet{T}(Set{T}(x for x in A if !(x ∈ B)))
_setdiff_impl(::InfiniteTrait, ::Any, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    PredicateSet{Any}(x -> (x ∈ A) && !(x ∈ B), "(A ∧ ¬B)")
_setdiff_impl(::InfiniteTrait, ::Any, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    PredicateSet{T}(x -> (x ∈ A) && !(x ∈ B), "(A ∧ ¬B)")

_symdiff_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    FiniteCivicSet{Any}(symdiff(Set{Any}(A), Set{Any}(B)))
_symdiff_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _symdiff_impl(FiniteTrait(), FiniteTrait(), B, A)
_symdiff_impl(_, _, A::CompositeCivicSet, B::AbstractCivicSet{T}) where T =
    PredicateSet{Any}(x -> (x ∈ A) ⊻ (x ∈ B), "(A ⊻ B)")
_symdiff_impl(_, _, A::AbstractCivicSet{T}, B::CompositeCivicSet) where T =
    _symdiff_impl(InfiniteTrait(), InfiniteTrait(), B, A)

_intersect_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::CompositeCivicSet) =
    FiniteCivicSet{Any}(Set{Any}(x for x in A if x ∈ B))
_intersect_impl(::InfiniteTrait, ::InfiniteTrait, A::CompositeCivicSet, B::CompositeCivicSet) =
    PredicateSet{Any}(x -> (x ∈ A) && (x ∈ B), "(A ∧ B)")

_union_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::CompositeCivicSet) =
    FiniteCivicSet{Any}(union(Set{Any}(A), Set{Any}(B)))
_union_impl(_, _, A::CompositeCivicSet, B::CompositeCivicSet) =
    PredicateSet{Any}(x -> (x ∈ A) || (x ∈ B), "(A ∨ B)")

_setdiff_impl(::FiniteTrait, ::Any, A::CompositeCivicSet, B::CompositeCivicSet) =
    FiniteCivicSet{Any}(Set{Any}(x for x in A if !(x ∈ B)))
_setdiff_impl(::InfiniteTrait, ::Any, A::CompositeCivicSet, B::CompositeCivicSet) =
    PredicateSet{Any}(x -> (x ∈ A) && !(x ∈ B), "(A ∧ ¬B)")

_symdiff_impl(::FiniteTrait, ::FiniteTrait, A::CompositeCivicSet, B::CompositeCivicSet) =
    FiniteCivicSet{Any}(symdiff(Set{Any}(A), Set{Any}(B)))
_symdiff_impl(_, _, A::CompositeCivicSet, B::CompositeCivicSet) =
    PredicateSet{Any}(x -> (x ∈ A) ⊻ (x ∈ B), "(A ⊻ B)")

for (fn, impl) in (
    (:civic_intersect, :_intersect_impl),
    (:civic_union,     :_union_impl),
    (:civic_setdiff,   :_setdiff_impl),
    (:civic_symdiff,   :_symdiff_impl),
)
    op_sym = fn === :civic_intersect ? :intersect :
             fn === :civic_union     ? :union :
             fn === :civic_setdiff   ? :setdiff : :symdiff
    sym_str = fn === :civic_intersect ? "∩" :
              fn === :civic_union     ? "∪" :
              fn === :civic_setdiff   ? "\\" : "△"

    @eval begin
        function $fn(
            A::CompositeCivicSet,
            B::S2;
            ledger::AbstractLedger = ActiveLedger(),
            parents::Vector{UInt64} = UInt64[]
        ) where {T, S2<:AbstractCivicSet{T}}
            na, nb = _operand_name(A), _operand_name(B)
            res = _with_label($impl(IsFinite(typeof(A)), IsFinite(S2), A, B), "($na $($sym_str) $nb)")
            tid = record!(ledger; source=:CivicSet, operation=$(QuoteNode(op_sym)), parents=parents,
                          signage="$na $($sym_str) $nb",
                          note="Composite/typed $($op_sym) of $na and $nb ($(_set_label(res)))")
            return Valid(res, tid)
        end

        function $fn(
            A::S1,
            B::CompositeCivicSet;
            ledger::AbstractLedger = ActiveLedger(),
            parents::Vector{UInt64} = UInt64[]
        ) where {T, S1<:AbstractCivicSet{T}}
            na, nb = _operand_name(A), _operand_name(B)
            res = _with_label($impl(IsFinite(S1), IsFinite(typeof(B)), A, B), "($na $($sym_str) $nb)")
            tid = record!(ledger; source=:CivicSet, operation=$(QuoteNode(op_sym)), parents=parents,
                          signage="$na $($sym_str) $nb",
                          note="Typed/composite $($op_sym) of $na and $nb ($(_set_label(res)))")
            return Valid(res, tid)
        end

        function $fn(
            A::CompositeCivicSet,
            B::CompositeCivicSet;
            ledger::AbstractLedger = ActiveLedger(),
            parents::Vector{UInt64} = UInt64[]
        )
            na, nb = _operand_name(A), _operand_name(B)
            res = _with_label($impl(IsFinite(typeof(A)), IsFinite(typeof(B)), A, B), "($na $($sym_str) $nb)")
            tid = record!(ledger; source=:CivicSet, operation=$(QuoteNode(op_sym)), parents=parents,
                          signage="$na $($sym_str) $nb",
                          note="Composite $($op_sym) of $na and $nb ($(_set_label(res)))")
            return Valid(res, tid)
        end
    end
end

# ------------------------------------------------------------------------------
# Higher Constructions, Functional Maps & Comprehension (×, 𝒫(A), Image, Pre-Image)
# ------------------------------------------------------------------------------

function civic_product(
    A::S1,
    B::S2;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T1, T2, S1<:AbstractCivicSet{T1}, S2<:AbstractCivicSet{T2}}
    na, nb = _operand_name(A), _operand_name(B)
    res = _with_label(_product_impl(IsFinite(S1), IsFinite(S2), A, B), "($na × $nb)")
    tid = record!(ledger; source=:CivicSet, operation=:product, parents=parents,
                  signage="$na × $nb", note="Cartesian product $na × $nb ($(_set_label(res)))")
    return Valid(res, tid)
end

function _product_impl(::FiniteTrait, ::FiniteTrait, A::AbstractCivicSet{T1}, B::AbstractCivicSet{T2}) where {T1, T2}
    pairs = Set{Tuple{T1, T2}}((a, b) for a in A for b in B)
    return FiniteCivicSet{Tuple{T1, T2}}(pairs)
end

_product_impl(_, _, A::AbstractCivicSet{T1}, B::AbstractCivicSet{T2}) where {T1, T2} =
    PredicateSet{Tuple{T1, T2}}(p -> (p[1] ∈ A) && (p[2] ∈ B), "$(_operand_name(A)) × $(_operand_name(B))")

const MAX_POWERSET_BITS = Sys.WORD_SIZE - 2

function civic_powerset(
    A::S;
    max_elements::Int = 16,
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S<:AbstractCivicSet{T}}
    IsFinite(S) isa FiniteTrait ||
        error("Cannot enumerate power set 𝒫(A) of infinite set $(typeof(A))")
    0 <= max_elements <= MAX_POWERSET_BITS ||
        throw(ArgumentError("max_elements ($max_elements) must be between 0 and implementation ceiling $MAX_POWERSET_BITS"))

    na = _operand_name(A)
    n = length(A)
    if n > max_elements
        vid = record!(ledger; source=:CivicSet, operation=:powerset, status=:Violation, parents=parents,
                      signage="𝒫($na) (|$na| ≤ $max_elements)",
                      note="Blocked powerset explosion: |$na| = $n exceeds cap $max_elements")
        return Violation(:PowersetExplosionGuard,
                         "Cardinality $n exceeds powerset safety cap $max_elements",
                         "𝒫($na) (|$na| ≤ $max_elements)", vid)
    end

    elems = collect(T, A)
    subsets = Set{FiniteCivicSet{T}}()
    for mask_bits in 0:((1 << n) - 1)
        sub = Set{T}()
        for i in 1:n
            if (mask_bits >> (i - 1)) & 1 == 1
                push!(sub, elems[i])
            end
        end
        push!(subsets, FiniteCivicSet{T}(sub))
    end

    res = FiniteCivicSet{FiniteCivicSet{T}}(subsets, "𝒫($na)")
    tid = record!(ledger; source=:CivicSet, operation=:powerset, parents=parents,
                  signage="𝒫($na)", note="Materialized power set of $na (2^$n = $(length(res)) subsets)")
    return Valid(res, tid)
end

function civic_image(
    f,
    A::S;
    codomain::Union{Type, Nothing} = nothing,
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S<:AbstractCivicSet{T}}
    IsFinite(S) isa FiniteTrait ||
        error("Cannot exhaustively compute direct image f(A) over infinite domain $(typeof(A))")

    na = _operand_name(A)
    fn_name = hasfield(typeof(f), :label) && !isempty(f.label) ? f.label : "f"
    mapped = [f(x) for x in A]
    lbl = "$fn_name($na)"

    res = if codomain !== nothing
        FiniteCivicSet{codomain}(Set{codomain}(mapped), lbl)
    elseif isempty(mapped)
        FiniteCivicSet{Any}(Set{Any}(), lbl)
    else
        FiniteCivicSet(Set(mapped); label=lbl)
    end

    tid = record!(ledger; source=:CivicSet, operation=:image, parents=parents,
                  signage="$fn_name($na) = {$fn_name(x) | x ∈ $na}",
                  note="Direct image $fn_name($na) ($(length(res)) distinct values)")
    return Valid(res, tid)
end

function civic_preimage(
    f,
    domain::S,
    codomain_subset::AbstractCivicSet{V};
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, V, S<:AbstractCivicSet{T}}
    nd = _operand_name(domain)
    nb = _operand_name(codomain_subset)
    fn_name = hasfield(typeof(f), :label) && !isempty(f.label) ? f.label : "f"
    pullback_pred = PredicateSet{T}(x -> f(x) ∈ codomain_subset, "$fn_name(x) ∈ $nb")
    res = _with_label(_intersect_impl(IsFinite(S), InfiniteTrait(), domain, pullback_pred), "$(fn_name)⁻¹($nb)")
    tid = record!(ledger; source=:CivicSet, operation=:preimage, parents=parents,
                  signage="$(fn_name)⁻¹($nb) = {x ∈ $nd | $fn_name(x) ∈ $nb}",
                  note="Pre-image $(fn_name)⁻¹($nb) over $nd ($(_set_label(res)))")
    return Valid(res, tid)
end

function civic_filter(
    pred,
    A::S;
    label::String = "P(x)",
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {T, S<:AbstractCivicSet{T}}
    na = _operand_name(A)
    sep = PredicateSet{T}(pred, label)
    res = _with_label(_intersect_impl(IsFinite(S), InfiniteTrait(), A, sep), "{x ∈ $na | $label}")
    tid = record!(ledger; source=:CivicSet, operation=:filter, parents=parents,
                  signage="{x ∈ $na | $label}", note="Comprehension filter over $na ($(_set_label(res)))")
    return Valid(res, tid)
end

# ------------------------------------------------------------------------------
# Pretty-Printers (Base.show — Safe Decoupled Display Without Infinite Loops)
# ------------------------------------------------------------------------------

function Base.show(io::IO, s::FiniteCivicSet{T}) where T
    name = isempty(s.label) ? "FiniteCivicSet{$T}" : s.label
    print(io, "$name(|S|=$(length(s)))")
end

function Base.show(io::IO, s::BitCivicSet{T}) where T
    name = isempty(s.label) ? "BitCivicSet{$T}" : s.label
    print(io, "$name(|S|=$(length(s))/$(length(s.universe)))")
end

function Base.show(io::IO, s::PredicateSet{T}) where T
    print(io, "PredicateSet{$T}({x | $(s.label)})")
end

function Base.show(io::IO, s::InfiniteGeneratorSet{T}) where T
    print(io, "InfiniteGeneratorSet{$T}($(s.label), ℵ₀)")
end

function Base.show(io::IO, s::CompositeCivicSet)
    name = isempty(s.label) ? "CompositeCivicSet" : s.label
    print(io, "$name(children=$(length(s.children)))")
end
