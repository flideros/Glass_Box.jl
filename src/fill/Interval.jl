# ==============================================================================
# Glass_Box — Phase 2: Structural Fill
# Module: Interval.jl
#
# Purpose & Scope:
#   Provides order-topological intervals (`AbstractCivicInterval{T}`), canonical
#   sorted disjoint interval sets (`IntervalSet{T}`), N-dimensional Cartesian
#   hyperrectangles (`IntervalBox{N, T}`), and Allen's 13-relation temporal
#   interval algebra for the Glass_Box Symbolic Domain Kernel.
#
# Mathematical & Architectural Attribution:
#   • Order Topology & Connected Convex Sets:
#     Models intervals as order-convex subsets of a totally ordered carrier
#     (T, ≤), distinguishing discrete step domains (`DiscreteTopology`, e.g.
#     `Integer`, `Date`) from dense/continuous domains (`DenseTopology`, e.g.
#     `Rational`, `Float64`, `DateTime`) via compile-time Holy Traits.
#   • Allen's Interval Algebra:
#     Classifies any pair of non-empty bounded intervals into one of 13 jointly
#     exhaustive, pairwise disjoint (JEPD) temporal relations (`:before`,
#     `:meets`, `:overlaps`, `:starts`, `:during`, `:finishes`, `:equals`, plus
#     converses) and computes exact 13 × 13 relational transitivity (`allen_compose`).
#   • Subgrade Integration (`CivicSet`, `CivicFiber`, `FOL`, `Provenance`):
#     Subtypes `AbstractCivicSet{T}` so `FOL.jl` quantifiers iterate discrete
#     intervals while blocking infinite enumeration over dense intervals and
#     unbounded rays, and emits `CivicResult` tokens (`Valid` / `Violation`)
#     for every checked constructor and Boolean set-algebra combinator.
#
# Generic Representations & Extension Points:
#   1. `HalfOpenInterval{T}`     [[s, e) — primary timeline & partition slice]
#   2. `ClosedInterval{T}`       [[s, e] — inclusive bounds & tolerances]
#   3. `OpenInterval{T}`         [(s, e) — strict interior bounds]
#   4. `LeftOpenInterval{T}`     [(s, e] — lookback / trailing windows]
#   5. `LeftRayInterval{T}`      [(-∞, e) / (-∞, e] — unbounded lower ray]
#   6. `RightRayInterval{T}`     [[s, +∞) / (s, +∞) — unbounded upper ray]
#   7. `IntervalSet{T}`          [Canonical sorted disjoint coalesced union]
#   8. `IntervalBox{N, T}`       [N-dimensional Cartesian box I₁ × ⋯ × Iₙ]
#   • Custom Ordered Types `T`: Any ordered type defining `<`, `<=`, `==`,
#     `hash`, and `-` works automatically; overload `domain_topology(::Type{T})`
#     and `atomic_step(::Type{T})` to opt into `DiscreteTopology`.
#
# Architectural Design Invariants & Boundary Contracts:
#   1. Canonical Half-Open Seams & Maximal Coalescing: `IntervalSet{T}` maintains
#      strictly sorted, non-overlapping, non-touching slices, automatically
#      merging adjacent `:meets` seams (`[a, m) ⊔ [m, b) = [a, b)`).
#   2. Endpoint Hygiene & Overflow Safety: Rejects `NaN` endpoints (`Violation`),
#      normalizes IEEE-754 `-0.0` to `+0.0` for consistent `==` and `hash`, and
#      guards `typemax(T)` boundaries before stepping discrete endpoints.
#   3. Zero-Allocation Proration (`fold_slices`): Folds values across canonical
#      slices without expanding discrete points or losing rational precision.
#
# Mathematical References:
#   - Allen, J. F. (1983). "Maintaining Knowledge about Temporal Intervals."
#     Communications of the ACM, 26(11), 832-843.
#   - Munkres, J. R. (2000). Topology (2nd ed., Ch. 2: Order Topology).
#   - Halmos, P. R. (1960). Naive Set Theory (Rings & Boolean Algebras of Sets).
#   - Hickey, T., Ju, Q., & Van Emden, M. H. (2001). "Interval Arithmetic: From
#     Principles to Implementation." J. ACM, 48(5), 1038-1068.
# ==============================================================================

using Dates

# ------------------------------------------------------------------------------
# Exports
# ------------------------------------------------------------------------------

export DomainTopologyTrait, DiscreteTopology, DenseTopology
export domain_topology, atomic_step, validate_endpoint, normalize_endpoint, can_step_forward
export AbstractCivicInterval, HalfOpenInterval, ClosedInterval, OpenInterval, LeftOpenInterval
export LeftRayInterval, RightRayInterval, empty_interval
export is_left_bounded, is_right_bounded, is_left_closed, is_right_closed
export left_endpoint, right_endpoint, to_half_open, measure
export half_open_interval, closed_interval, open_interval, left_open_interval
export split_at, coalesce_intervals, hull, interval_intersect
export ALLEN_RELATIONS, allen_relation, allen_converse, allen_disjoint, allen_overlaps, allen_compose
export IntervalSet, slices, fold_slices
export civic_union, civic_intersect, civic_diff, civic_symdiff, civic_complement, common_refinement
export IntervalBox, box_intersect

# ------------------------------------------------------------------------------
# Domain Topology Traits & Endpoint Hygiene
# ------------------------------------------------------------------------------

abstract type DomainTopologyTrait end
struct DiscreteTopology <: DomainTopologyTrait end
struct DenseTopology <: DomainTopologyTrait end

domain_topology(::Type) = DenseTopology()
domain_topology(::Type{<:Integer}) = DiscreteTopology()
domain_topology(::Type{Date}) = DiscreteTopology()
domain_topology(x) = domain_topology(typeof(x))

atomic_step(::Type{T}) where {T<:Integer} = oneunit(T)
atomic_step(::Type{Date}) = Day(1)
atomic_step(x) = atomic_step(typeof(x))

validate_endpoint(x) = true
validate_endpoint(x::AbstractFloat) = !isnan(x)

normalize_endpoint(x) = x
normalize_endpoint(x::AbstractFloat) = ifelse(iszero(x), zero(x), x)

can_step_forward(x) = true
can_step_forward(x::T) where {T<:Integer} = x < typemax(T)

# ------------------------------------------------------------------------------
# Abstract & Concrete Interval Hierarchy (<: AbstractCivicSet{T})
# ------------------------------------------------------------------------------

abstract type AbstractCivicInterval{T} <: AbstractCivicSet{T} end

"""
    HalfOpenInterval{T}

Half-open interval `[start, stop)` = `{x ∈ T | start <= x < stop}`.
Primary interval representation for timelines, shifts, and partition slices.
"""
struct HalfOpenInterval{T} <: AbstractCivicInterval{T}
    start::T
    stop::T
    label::String
    function HalfOpenInterval{T}(s::T, e::T, label::AbstractString="") where {T}
        validate_endpoint(s) || throw(ArgumentError("Invalid start endpoint: $s"))
        validate_endpoint(e) || throw(ArgumentError("Invalid stop endpoint: $e"))
        ns, ne = normalize_endpoint(s), normalize_endpoint(e)
        ns <= ne || throw(ArgumentError("HalfOpenInterval requires start <= stop, got [$ns, $ne)"))
        lbl = isempty(label) ? "[$ns, $ne)" : String(label)
        return new{T}(ns, ne, lbl)
    end
end

HalfOpenInterval(s::T, e::T; label::AbstractString="") where {T} = HalfOpenInterval{T}(s, e, label)
HalfOpenInterval(s, e; label::AbstractString="") = HalfOpenInterval(promote(s, e)...; label=label)

"""
    ClosedInterval{T}

Closed interval `[start, stop]` = `{x ∈ T | start <= x <= stop}`.
"""
struct ClosedInterval{T} <: AbstractCivicInterval{T}
    start::T
    stop::T
    empty_flag::Bool
    label::String
    function ClosedInterval{T}(s::T, e::T, empty_flag::Bool=false, label::AbstractString="") where {T}
        validate_endpoint(s) || throw(ArgumentError("Invalid start endpoint: $s"))
        validate_endpoint(e) || throw(ArgumentError("Invalid stop endpoint: $e"))
        ns, ne = normalize_endpoint(s), normalize_endpoint(e)
        is_emp = empty_flag || (ns > ne)
        lbl = isempty(label) ? (is_emp ? "∅" : "[$ns, $ne]") : String(label)
        return new{T}(ns, ne, is_emp, lbl)
    end
end

ClosedInterval(s::T, e::T; label::AbstractString="") where {T} = ClosedInterval{T}(s, e, s > e, label)
ClosedInterval(s, e; label::AbstractString="") = ClosedInterval(promote(s, e)...; label=label)

"""
    OpenInterval{T}

Open interval `(start, stop)` = `{x ∈ T | start < x < stop}`.
"""
struct OpenInterval{T} <: AbstractCivicInterval{T}
    start::T
    stop::T
    label::String
    function OpenInterval{T}(s::T, e::T, label::AbstractString="") where {T}
        validate_endpoint(s) || throw(ArgumentError("Invalid start endpoint: $s"))
        validate_endpoint(e) || throw(ArgumentError("Invalid stop endpoint: $e"))
        ns, ne = normalize_endpoint(s), normalize_endpoint(e)
        ns <= ne || throw(ArgumentError("OpenInterval requires start <= stop, got ($ns, $ne)"))
        lbl = isempty(label) ? "($ns, $ne)" : String(label)
        return new{T}(ns, ne, lbl)
    end
end

OpenInterval(s::T, e::T; label::AbstractString="") where {T} = OpenInterval{T}(s, e, label)
OpenInterval(s, e; label::AbstractString="") = OpenInterval(promote(s, e)...; label=label)

"""
    LeftOpenInterval{T}

Left-open, right-closed interval `(start, stop]` = `{x ∈ T | start < x <= stop}`.
"""
struct LeftOpenInterval{T} <: AbstractCivicInterval{T}
    start::T
    stop::T
    label::String
    function LeftOpenInterval{T}(s::T, e::T, label::AbstractString="") where {T}
        validate_endpoint(s) || throw(ArgumentError("Invalid start endpoint: $s"))
        validate_endpoint(e) || throw(ArgumentError("Invalid stop endpoint: $e"))
        ns, ne = normalize_endpoint(s), normalize_endpoint(e)
        ns <= ne || throw(ArgumentError("LeftOpenInterval requires start <= stop, got ($ns, $ne]"))
        lbl = isempty(label) ? "($ns, $ne]" : String(label)
        return new{T}(ns, ne, lbl)
    end
end

LeftOpenInterval(s::T, e::T; label::AbstractString="") where {T} = LeftOpenInterval{T}(s, e, label)
LeftOpenInterval(s, e; label::AbstractString="") = LeftOpenInterval(promote(s, e)...; label=label)

"""
    LeftRayInterval{T}

Unbounded left ray `(-∞, stop)` or `(-∞, stop]`.
"""
struct LeftRayInterval{T} <: AbstractCivicInterval{T}
    stop::T
    right_closed::Bool
    label::String
    function LeftRayInterval{T}(e::T; closed::Bool=false, label::AbstractString="") where {T}
        validate_endpoint(e) || throw(ArgumentError("Invalid stop endpoint: $e"))
        ne = normalize_endpoint(e)
        br = closed ? "]" : ")"
        lbl = isempty(label) ? "(-∞, $ne$br" : String(label)
        return new{T}(ne, closed, lbl)
    end
end

LeftRayInterval(e; closed::Bool=false, label::AbstractString="") =
    LeftRayInterval{typeof(e)}(e; closed=closed, label=label)

"""
    RightRayInterval{T}

Unbounded right ray `[start, +∞)` or `(start, +∞)`.
"""
struct RightRayInterval{T} <: AbstractCivicInterval{T}
    start::T
    left_closed::Bool
    label::String
    function RightRayInterval{T}(s::T; closed::Bool=true, label::AbstractString="") where {T}
        validate_endpoint(s) || throw(ArgumentError("Invalid start endpoint: $s"))
        ns = normalize_endpoint(s)
        bl = closed ? "[" : "("
        lbl = isempty(label) ? "$bl$ns, +∞)" : String(label)
        return new{T}(ns, closed, lbl)
    end
end

RightRayInterval(s; closed::Bool=true, label::AbstractString="") =
    RightRayInterval{typeof(s)}(s; closed=closed, label=label)

empty_interval(::Type{T}) where {T<:Number} = HalfOpenInterval{T}(zero(T), zero(T), "∅")
empty_interval(::Type{Date}) = HalfOpenInterval{Date}(Date(1970, 1, 1), Date(1970, 1, 1), "∅")
empty_interval(::Type{DateTime}) = HalfOpenInterval{DateTime}(DateTime(1970, 1, 1), DateTime(1970, 1, 1), "∅")

# ------------------------------------------------------------------------------
# Boundary Introspection, Emptiness, Membership & Traits
# ------------------------------------------------------------------------------

is_left_bounded(::AbstractCivicInterval) = true
is_left_bounded(::LeftRayInterval) = false

is_right_bounded(::AbstractCivicInterval) = true
is_right_bounded(::RightRayInterval) = false

is_left_closed(::HalfOpenInterval) = true
is_left_closed(I::ClosedInterval) = !I.empty_flag
is_left_closed(::OpenInterval) = false
is_left_closed(::LeftOpenInterval) = false
is_left_closed(::LeftRayInterval) = false
is_left_closed(I::RightRayInterval) = I.left_closed

is_right_closed(::HalfOpenInterval) = false
is_right_closed(I::ClosedInterval) = !I.empty_flag
is_right_closed(::OpenInterval) = false
is_right_closed(::LeftOpenInterval) = true
is_right_closed(I::LeftRayInterval) = I.right_closed
is_right_closed(::RightRayInterval) = false

left_endpoint(I::Union{HalfOpenInterval,ClosedInterval,OpenInterval,LeftOpenInterval,RightRayInterval}) = I.start
right_endpoint(I::Union{HalfOpenInterval,ClosedInterval,OpenInterval,LeftOpenInterval,LeftRayInterval}) = I.stop

set_label(I::AbstractCivicInterval) = I.label

Base.isempty(I::HalfOpenInterval) = !(I.start < I.stop)
Base.isempty(I::ClosedInterval) = I.empty_flag || (I.start > I.stop)
Base.isempty(I::LeftOpenInterval) = !(I.start < I.stop)
Base.isempty(::LeftRayInterval) = false
Base.isempty(::RightRayInterval) = false

Base.isempty(I::OpenInterval{T}) where {T} = _open_isempty(domain_topology(T), I)
_open_isempty(::DenseTopology, I::OpenInterval) = !(I.start < I.stop)
function _open_isempty(::DiscreteTopology, I::OpenInterval{T}) where {T}
    I.start >= I.stop && return true
    can_step_forward(I.start) || return true
    return !(I.start + atomic_step(T) < I.stop)
end

Base.in(x, I::AbstractCivicInterval{T}) where {T} = false
function Base.in(x::T, I::HalfOpenInterval{T}) where {T}
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.start <= nx < I.stop
end
function Base.in(x::T, I::ClosedInterval{T}) where {T}
    isempty(I) && return false
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.start <= nx <= I.stop
end
function Base.in(x::T, I::OpenInterval{T}) where {T}
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.start < nx < I.stop
end
function Base.in(x::T, I::LeftOpenInterval{T}) where {T}
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.start < nx <= I.stop
end
function Base.in(x::T, I::LeftRayInterval{T}) where {T}
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.right_closed ? (nx <= I.stop) : (nx < I.stop)
end
function Base.in(x::T, I::RightRayInterval{T}) where {T}
    validate_endpoint(x) || return false
    nx = normalize_endpoint(x)
    return I.left_closed ? (I.start <= nx) : (I.start < nx)
end

# Holy Traits Integration with CivicSet.jl
IsFinite(::Type{<:Union{LeftRayInterval,RightRayInterval}}) = InfiniteTrait()
IsFinite(::Type{<:AbstractCivicInterval{T}}) where {T} =
    domain_topology(T) isa DiscreteTopology ? FiniteTrait() : InfiniteTrait()

IsCountable(::Type{<:AbstractCivicInterval{T}}) where {T<:AbstractFloat} = UncountableTrait()
IsCountable(::Type{<:AbstractCivicInterval}) = CountableTrait()

# Discrete Iteration & Length
function Base.length(I::AbstractCivicInterval{T}) where {T}
    domain_topology(T) isa DiscreteTopology ||
        throw(ArgumentError("length is only defined for discrete intervals; use measure(I) for dense domains"))
    isempty(I) && return 0
    ho = to_half_open(I)
    step = atomic_step(T)
    return Int(div(ho.stop - ho.start, step))
end

function Base.iterate(I::AbstractCivicInterval{T}) where {T}
    domain_topology(T) isa DiscreteTopology ||
        throw(ArgumentError("Cannot iterate over dense interval of type $T"))
    isempty(I) && return nothing
    ho = to_half_open(I)
    return (ho.start, ho.start)
end

function Base.iterate(I::AbstractCivicInterval{T}, state::T) where {T}
    ho = to_half_open(I)
    nxt = state + atomic_step(T)
    return nxt < ho.stop ? (nxt, nxt) : nothing
end

to_half_open(I::HalfOpenInterval) = I
function to_half_open(I::AbstractCivicInterval{T}) where {T}
    domain_topology(T) isa DiscreteTopology ||
        throw(ArgumentError("to_half_open requires DiscreteTopology, got $T"))
    is_left_bounded(I) && is_right_bounded(I) ||
        throw(ArgumentError("Cannot convert unbounded ray to HalfOpenInterval"))
    isempty(I) && return empty_interval(T)
    step = atomic_step(T)
    s = is_left_closed(I) ? left_endpoint(I) : begin
        can_step_forward(left_endpoint(I)) || throw(OverflowError("Left endpoint at typemax($T)"))
        left_endpoint(I) + step
    end
    e = is_right_closed(I) ? begin
        can_step_forward(right_endpoint(I)) || throw(OverflowError("Right endpoint at typemax($T)"))
        right_endpoint(I) + step
    end : right_endpoint(I)
    return HalfOpenInterval{T}(s, e, I.label)
end

function measure(I::AbstractCivicInterval{T}) where {T}
    (!is_left_bounded(I) || !is_right_bounded(I)) && return Inf
    isempty(I) && return zero(right_endpoint(I) - left_endpoint(I))
    return right_endpoint(I) - left_endpoint(I)
end

# ------------------------------------------------------------------------------
# Provenance-Aware Constructors
# ------------------------------------------------------------------------------

function _checked_interval(
    ctor,
    op::Symbol,
    b_left::AbstractString,
    b_right::AbstractString,
    s,
    e;
    label::AbstractString="",
    ledger::AbstractLedger=NullLedger(),
    parents::Vector{UInt64}=UInt64[],)
    if !validate_endpoint(s) || !validate_endpoint(e)
        sig = "$(b_left)$s, $e$(b_right)"
        tok = record!(ledger; source=:Interval, operation=op, status=:Violation,
                      signage=sig, parents=parents, note="Invalid NaN endpoint")
        return Violation(:InvalidEndpoint, "Interval endpoints cannot be NaN", sig, tok)
    end
    ps, pe = promote(s, e)
    if ps > pe
        sig = "$(b_left)$ps, $pe$(b_right)"
        tok = record!(ledger; source=:Interval, operation=op, status=:Violation,
                      signage=sig, parents=parents, note="start > stop")
        return Violation(:InvalidInterval, "Interval requires start <= stop ($ps > $pe)", sig, tok)
    end
    iv = ctor(ps, pe; label=label)
    tok = record!(ledger; source=:Interval, operation=op, status=:Valid,
        signage=set_label(iv), parents=parents)
    return Valid(iv, tok)
end

half_open_interval(s, e; kwargs...) = _checked_interval(HalfOpenInterval, :half_open_interval, "[", ")", s, e; kwargs...)
closed_interval(s, e; kwargs...) = _checked_interval(ClosedInterval, :closed_interval, "[", "]", s, e; kwargs...)
open_interval(s, e; kwargs...) = _checked_interval(OpenInterval, :open_interval, "(", ")", s, e; kwargs...)
left_open_interval(s, e; kwargs...) = _checked_interval(LeftOpenInterval, :left_open_interval, "(", "]", s, e; kwargs...)

# ------------------------------------------------------------------------------
# Single-Interval Geometry: Split, Coalesce, Intersect & Hull
# ------------------------------------------------------------------------------

function _build_bounded_interval(::Type{T}, s::T, lc::Bool, e::T, rc::Bool, label::AbstractString="") where {T}
    if lc && !rc
        return HalfOpenInterval{T}(s, e, label)
    elseif lc && rc
        return ClosedInterval{T}(s, e, s > e, label)
    elseif !lc && !rc
        return OpenInterval{T}(s, e, label)
    else
        return LeftOpenInterval{T}(s, e, label)
    end
end

function split_at(I::AbstractCivicInterval{T}, m::T) where {T}
    validate_endpoint(m) || throw(ArgumentError("Invalid split point: $m"))
    nm = normalize_endpoint(m)
    isempty(I) && return (empty_interval(T), empty_interval(T))

    if is_left_bounded(I) && (nm < left_endpoint(I) || (nm == left_endpoint(I) && !is_left_closed(I)))
        return (empty_interval(T), I)
    end
    if is_right_bounded(I) && (nm > right_endpoint(I) || (nm == right_endpoint(I) && !is_right_closed(I)))
        return (I, empty_interval(T))
    end
    if is_left_bounded(I) && nm == left_endpoint(I) && is_left_closed(I)
        return (empty_interval(T), I)
    end

    left_part = is_left_bounded(I) ?
        _build_bounded_interval(T, left_endpoint(I), is_left_closed(I), nm, false) :
        LeftRayInterval{T}(nm; closed=false)

    right_part = is_right_bounded(I) ?
        _build_bounded_interval(T, nm, true, right_endpoint(I), is_right_closed(I)) :
        RightRayInterval{T}(nm; closed=true)

    return (left_part, right_part)
end

function _intervals_touch_or_overlap(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    (isempty(A) || isempty(B)) && return false
    if is_left_bounded(A) && is_left_bounded(B)
        if left_endpoint(A) > left_endpoint(B) ||
           (left_endpoint(A) == left_endpoint(B) && !is_left_closed(A) && is_left_closed(B))
            return _intervals_touch_or_overlap(B, A)
        end
    elseif !is_left_bounded(B) && is_left_bounded(A)
        return _intervals_touch_or_overlap(B, A)
    end

    !is_right_bounded(A) && return true
    !is_left_bounded(B) && return true

    ar = right_endpoint(A)
    bl = left_endpoint(B)
    if ar > bl
        return true
    elseif ar == bl
        return is_right_closed(A) || is_left_closed(B)
    else
        if domain_topology(T) isa DiscreteTopology
            step = atomic_step(T)
            a_eff_end = is_right_closed(A) ? ar : (ar - step)
            b_eff_start = is_left_closed(B) ? bl : (bl + step)
            return can_step_forward(a_eff_end) && (a_eff_end + step >= b_eff_start)
        end
        return false
    end
end

function coalesce_intervals(
    A::AbstractCivicInterval{T},
    B::AbstractCivicInterval{T};
    ledger::AbstractLedger=NullLedger(),
    parents::Vector{UInt64}=UInt64[],
) where {T}
    if isempty(A)
        tok = record!(ledger; source=:Interval, operation=:coalesce, status=:Valid, signage=set_label(B), parents=parents)
        return Valid(B, tok)
    end
    if isempty(B)
        tok = record!(ledger; source=:Interval, operation=:coalesce, status=:Valid, signage=set_label(A), parents=parents)
        return Valid(A, tok)
    end
    if !_intervals_touch_or_overlap(A, B)
        sig = "$(set_label(A)) ⊔ $(set_label(B))"
        tok = record!(ledger; source=:Interval, operation=:coalesce, status=:Violation,
                      signage=sig, parents=parents, note="Disjoint intervals cannot coalesce")
        return Violation(:DisjointIntervals, "Intervals $(set_label(A)) and $(set_label(B)) are separated by a gap", sig, tok)
    end

    merged = hull(A, B)
    tok = record!(ledger; source=:Interval, operation=:coalesce, status=:Valid,
        signage="$(set_label(A)) ∪ $(set_label(B)) = $(set_label(merged))", parents=parents)
    return Valid(merged, tok)
end

function hull(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    isempty(A) && return B
    isempty(B) && return A

    lb = is_left_bounded(A) && is_left_bounded(B)
    rb = is_right_bounded(A) && is_right_bounded(B)

    s, lc = if !lb
        (nothing, false)
    elseif left_endpoint(A) < left_endpoint(B)
        (left_endpoint(A), is_left_closed(A))
    elseif left_endpoint(B) < left_endpoint(A)
        (left_endpoint(B), is_left_closed(B))
    else
        (left_endpoint(A), is_left_closed(A) || is_left_closed(B))
    end

    e, rc = if !rb
        (nothing, false)
    elseif right_endpoint(A) > right_endpoint(B)
        (right_endpoint(A), is_right_closed(A))
    elseif right_endpoint(B) > right_endpoint(A)
        (right_endpoint(B), is_right_closed(B))
    else
        (right_endpoint(A), is_right_closed(A) || is_right_closed(B))
    end

    if !lb && !rb
        throw(ArgumentError("Full line (-∞, +∞) requires IntervalSet"))
    elseif !lb
        return LeftRayInterval{T}(e; closed=rc)
    elseif !rb
        return RightRayInterval{T}(s; closed=lc)
    else
        return _build_bounded_interval(T, s, lc, e, rc)
    end
end

function interval_intersect(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    (isempty(A) || isempty(B)) && return empty_interval(T)

    lb = is_left_bounded(A) || is_left_bounded(B)
    rb = is_right_bounded(A) || is_right_bounded(B)

    s, lc = if !is_left_bounded(A) && !is_left_bounded(B)
        (nothing, false)
    elseif !is_left_bounded(A)
        (left_endpoint(B), is_left_closed(B))
    elseif !is_left_bounded(B)
        (left_endpoint(A), is_left_closed(A))
    elseif left_endpoint(A) > left_endpoint(B)
        (left_endpoint(A), is_left_closed(A))
    elseif left_endpoint(B) > left_endpoint(A)
        (left_endpoint(B), is_left_closed(B))
    else
        (left_endpoint(A), is_left_closed(A) && is_left_closed(B))
    end

    e, rc = if !is_right_bounded(A) && !is_right_bounded(B)
        (nothing, false)
    elseif !is_right_bounded(A)
        (right_endpoint(B), is_right_closed(B))
    elseif !is_right_bounded(B)
        (right_endpoint(A), is_right_closed(A))
    elseif right_endpoint(A) < right_endpoint(B)
        (right_endpoint(A), is_right_closed(A))
    elseif right_endpoint(B) < right_endpoint(A)
        (right_endpoint(B), is_right_closed(B))
    else
        (right_endpoint(A), is_right_closed(A) && is_right_closed(B))
    end

    if !lb
        return LeftRayInterval{T}(e; closed=rc)
    elseif !rb
        return RightRayInterval{T}(s; closed=lc)
    else
        s > e && return empty_interval(T)
        (s == e && !(lc && rc)) && return empty_interval(T)
        iv = _build_bounded_interval(T, s, lc, e, rc)
        return isempty(iv) ? empty_interval(T) : iv
    end
end

# ------------------------------------------------------------------------------
# Allen's 13 Interval Relations & 13×13 Composition Table (Allen, 1983)
# ------------------------------------------------------------------------------

const ALLEN_RELATIONS = (
    :before, :after,
    :meets, :met_by,
    :overlaps, :overlapped_by,
    :starts, :started_by,
    :during, :contains,
    :finishes, :finished_by,
    :equals,
)

function allen_relation(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    (isempty(A) || isempty(B)) && throw(ArgumentError("Allen relations require non-empty intervals"))
    (is_left_bounded(A) && is_right_bounded(A) && is_left_bounded(B) && is_right_bounded(B)) ||
        throw(ArgumentError("Allen relations require bounded intervals"))

    a1, a2 = domain_topology(T) isa DiscreteTopology ?
        (left_endpoint(to_half_open(A)), right_endpoint(to_half_open(A))) :
        (left_endpoint(A), right_endpoint(A))
    b1, b2 = domain_topology(T) isa DiscreteTopology ?
        (left_endpoint(to_half_open(B)), right_endpoint(to_half_open(B))) :
        (left_endpoint(B), right_endpoint(B))

    if a2 < b1
        return :before
    elseif a1 > b2
        return :after
    elseif a2 == b1
        return :meets
    elseif a1 == b2
        return :met_by
    elseif a1 < b1 && b1 < a2 && a2 < b2
        return :overlaps
    elseif b1 < a1 && a1 < b2 && b2 < a2
        return :overlapped_by
    elseif a1 == b1 && a2 < b2
        return :starts
    elseif a1 == b1 && a2 > b2
        return :started_by
    elseif a1 > b1 && a2 < b2
        return :during
    elseif a1 < b1 && a2 > b2
        return :contains
    elseif a1 > b1 && a2 == b2
        return :finishes
    elseif a1 < b1 && a2 == b2
        return :finished_by
    else
        return :equals
    end
end

const _ALLEN_CONVERSE = Dict{Symbol,Symbol}(
    :before => :after, :after => :before,
    :meets => :met_by, :met_by => :meets,
    :overlaps => :overlapped_by, :overlapped_by => :overlaps,
    :starts => :started_by, :started_by => :starts,
    :during => :contains, :contains => :during,
    :finishes => :finished_by, :finished_by => :finishes,
    :equals => :equals,
)

allen_converse(r::Symbol) = _ALLEN_CONVERSE[r]
allen_disjoint(A::AbstractCivicInterval, B::AbstractCivicInterval) =
    isempty(A) || isempty(B) || (allen_relation(A, B) in (:before, :after, :meets, :met_by))
allen_overlaps(A::AbstractCivicInterval, B::AbstractCivicInterval) = !allen_disjoint(A, B)

const _ALLEN_TRANSITIVITY = let
    tbl = Dict{Tuple{Symbol,Symbol},Vector{Symbol}}(
        (r1, r2) => Symbol[] for r1 in ALLEN_RELATIONS for r2 in ALLEN_RELATIONS
            )
    pts = [HalfOpenInterval(i, j) for i in 0:6 for j in (i + 1):6]
        for a in pts, b in pts
            r1 = allen_relation(a, b)
            for c in pts
                r2 = allen_relation(b, c)
                r3 = allen_relation(a, c)
                vec = tbl[(r1, r2)]
                r3 in vec || push!(vec, r3)
            end
        end
        Dict{Tuple{Symbol,Symbol},Tuple{Vararg{Symbol}}}(
            k => Tuple(r for r in ALLEN_RELATIONS if r in v) for (k, v) in tbl
                )
            end

function allen_compose(r1::Symbol, r2::Symbol)
    r1 == :equals && return FiniteCivicSet([r2]; label="compose(:equals, :$r2)")
    r2 == :equals && return FiniteCivicSet([r1]; label="compose(:$r1, :equals)")
    rels = _ALLEN_TRANSITIVITY[(r1, r2)]
    return FiniteCivicSet(collect(rels); label="compose(:$r1, :$r2)")
end

# ------------------------------------------------------------------------------
# Canonical IntervalSet{T} (<: AbstractCivicSet{T}) & Boolean Algebra
# ------------------------------------------------------------------------------

struct IntervalSet{T} <: AbstractCivicSet{T}
    intervals::Vector{AbstractCivicInterval{T}}
    label::String
    function IntervalSet{T}(raw::AbstractVector{<:AbstractCivicInterval{T}}, label::AbstractString="") where {T}
        canon = _canonicalize_intervals(T, raw)
        lbl = isempty(label) ? (isempty(canon) ? "∅" : join(set_label.(canon), " ⊔ ")) : String(label)
        return new{T}(canon, lbl)
    end
end

IntervalSet{T}(; label::AbstractString="") where {T} = IntervalSet{T}(AbstractCivicInterval{T}[], label)
IntervalSet(I::AbstractCivicInterval{T}; label::AbstractString="") where {T} =
    IntervalSet{T}(AbstractCivicInterval{T}[I], label)
IntervalSet(raw::AbstractVector{<:AbstractCivicInterval{T}}; label::AbstractString="") where {T} =
    IntervalSet{T}(raw, label)

function _canonicalize_intervals(::Type{T}, raw::AbstractVector{<:AbstractCivicInterval{T}}) where {T}
    non_empty = AbstractCivicInterval{T}[]
    for iv in raw
        isempty(iv) && continue
        if domain_topology(T) isa DiscreteTopology && is_left_bounded(iv) && is_right_bounded(iv)
            push!(non_empty, to_half_open(iv))
        else
            push!(non_empty, iv)
        end
    end
    isempty(non_empty) && return non_empty

    sort!(non_empty; lt = (a, b) -> begin
        lba, lbb = is_left_bounded(a), is_left_bounded(b)
        lba != lbb && return !lba
        if lba
            sa, sb = left_endpoint(a), left_endpoint(b)
            sa != sb && return sa < sb
        end
        return is_left_closed(a) && !is_left_closed(b)
    end)

    merged = AbstractCivicInterval{T}[non_empty[1]]
    for i in 2:length(non_empty)
        curr = merged[end]
        nxt = non_empty[i]
        if _intervals_touch_or_overlap(curr, nxt)
            merged[end] = hull(curr, nxt)
        else
            push!(merged, nxt)
        end
    end
    return merged
end

set_label(S::IntervalSet) = S.label
Base.isempty(S::IntervalSet) = isempty(S.intervals)
slices(S::IntervalSet) = S.intervals
Base.in(x, S::IntervalSet{T}) where {T} = any(iv -> x in iv, S.intervals)

IsFinite(::Type{IntervalSet{T}}) where {T} =
    domain_topology(T) isa DiscreteTopology ? FiniteTrait() : InfiniteTrait()
IsCountable(::Type{IntervalSet{T}}) where {T<:AbstractFloat} = UncountableTrait()
IsCountable(::Type{IntervalSet}) = CountableTrait()

function Base.length(S::IntervalSet{T}) where {T}
    domain_topology(T) isa DiscreteTopology ||
        throw(ArgumentError("length requires DiscreteTopology; use measure(S) for dense domains"))
    return sum(length, S.intervals; init=0)
end

measure(S::IntervalSet{T}) where {T} =
    isempty(S) ? zero(measure(empty_interval(T))) : sum(measure, S.intervals)

function Base.iterate(S::IntervalSet{T}) where {T}
    isempty(S) && return nothing
    st = iterate(S.intervals[1])
    st === nothing && return nothing
    return (st[1], (1, st[2]))
end

function Base.iterate(S::IntervalSet{T}, state) where {T}
    idx, inner = state
    st = iterate(S.intervals[idx], inner)
    st !== nothing && return (st[1], (idx, st[2]))
    idx += 1
    while idx <= length(S.intervals)
        st2 = iterate(S.intervals[idx])
        st2 !== nothing && return (st2[1], (idx, st2[2]))
        idx += 1
    end
    return nothing
end

function fold_slices(f, S::IntervalSet; init)
    acc = init
    for iv in S.intervals
        acc = f(acc, iv)
    end
    return acc
end

function _subtract_single(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    (isempty(A) || isempty(B) || isempty(interval_intersect(A, B))) && return AbstractCivicInterval{T}[A]
    out = AbstractCivicInterval{T}[]

    if is_left_bounded(B)
        bl = left_endpoint(B)
        bl_closed = is_left_closed(B)
        if !is_left_bounded(A)
            push!(out, LeftRayInterval{T}(bl; closed=!bl_closed))
        else
            al = left_endpoint(A)
            al_closed = is_left_closed(A)
            if al < bl || (al == bl && al_closed && !bl_closed)
                iv = _build_bounded_interval(T, al, al_closed, bl, !bl_closed)
                !isempty(iv) && push!(out, iv)
            end
        end
    end

    if is_right_bounded(B)
        br = right_endpoint(B)
        br_closed = is_right_closed(B)
        if !is_right_bounded(A)
            push!(out, RightRayInterval{T}(br; closed=!br_closed))
        else
            ar = right_endpoint(A)
            ar_closed = is_right_closed(A)
            if ar > br || (ar == br && ar_closed && !br_closed)
                iv = _build_bounded_interval(T, br, !br_closed, ar, ar_closed)
                !isempty(iv) && push!(out, iv)
            end
        end
    end
    return out
end

function civic_union(A::IntervalSet{T}, B::IntervalSet{T};
    ledger::AbstractLedger=NullLedger(), parents::Vector{UInt64}=UInt64[]) where {T}
    res = IntervalSet{T}(vcat(A.intervals, B.intervals))
    tok = record!(ledger; source=:IntervalSet, operation=:civic_union, status=:Valid,
        signage="($(set_label(A))) ∪ ($(set_label(B))) = $(set_label(res))", parents=parents)
    return Valid(res, tok)
end

function civic_intersect(A::IntervalSet{T}, B::IntervalSet{T};
    ledger::AbstractLedger=NullLedger(), parents::Vector{UInt64}=UInt64[]) where {T}
    pieces = AbstractCivicInterval{T}[]
    for a in A.intervals, b in B.intervals
        inter = interval_intersect(a, b)
        !isempty(inter) && push!(pieces, inter)
    end
    res = IntervalSet{T}(pieces)
    tok = record!(ledger; source=:IntervalSet, operation=:civic_intersect, status=:Valid,
        signage="($(set_label(A))) ∩ ($(set_label(B))) = $(set_label(res))", parents=parents)
    return Valid(res, tok)
end

function civic_diff(A::IntervalSet{T}, B::IntervalSet{T};
    ledger::AbstractLedger=NullLedger(), parents::Vector{UInt64}=UInt64[]) where {T}
    pieces = AbstractCivicInterval{T}[a for a in A.intervals]
    for b in B.intervals
        next_pieces = AbstractCivicInterval{T}[]
        for p in pieces
            append!(next_pieces, _subtract_single(p, b))
        end
        pieces = next_pieces
    end
    res = IntervalSet{T}(pieces)
    tok = record!(ledger; source=:IntervalSet, operation=:civic_diff, status=:Valid,
        signage="($(set_label(A))) \\ ($(set_label(B))) = $(set_label(res))", parents=parents)
    return Valid(res, tok)
end

function civic_symdiff(A::IntervalSet{T}, B::IntervalSet{T};
    ledger::AbstractLedger=NullLedger(), parents::Vector{UInt64}=UInt64[]) where {T}
    d1 = civic_diff(A, B).value
    d2 = civic_diff(B, A).value
    res = IntervalSet{T}(vcat(d1.intervals, d2.intervals))
    tok = record!(ledger; source=:IntervalSet, operation=:civic_symdiff, status=:Valid,
        signage="($(set_label(A))) △ ($(set_label(B))) = $(set_label(res))", parents=parents)
    return Valid(res, tok)
end

function civic_complement(A::IntervalSet{T}, horizon::AbstractCivicInterval{T};
    ledger::AbstractLedger=NullLedger(), parents::Vector{UInt64}=UInt64[]) where {T}
    res = civic_diff(IntervalSet(horizon), A).value
    tok = record!(ledger; source=:IntervalSet, operation=:civic_complement, status=:Valid,
        signage="$(set_label(horizon)) \\ ($(set_label(A))) = $(set_label(res))", parents=parents)
    return Valid(res, tok)
end

function common_refinement(A::IntervalSet{T}, B::IntervalSet{T}) where {T}
    all_ivs = vcat(A.intervals, B.intervals)
    isempty(all_ivs) && return IntervalSet{T}()
    cuts = T[]
    for iv in all_ivs
        is_left_bounded(iv) && push!(cuts, left_endpoint(iv))
        is_right_bounded(iv) && push!(cuts, right_endpoint(iv))
    end
    sort!(unique!(cuts))
    pieces = AbstractCivicInterval{T}[]
    for iv in all_ivs
        rem = iv
        for c in cuts
            isempty(rem) && break
            l_part, r_part = split_at(rem, c)
            !isempty(l_part) && push!(pieces, l_part)
            rem = r_part
        end
        !isempty(rem) && push!(pieces, rem)
    end
    uniq = AbstractCivicInterval{T}[]
    for p in pieces
        any(u -> u == p, uniq) || push!(uniq, p)
    end
    return IntervalSet{T}(uniq)
end

# ------------------------------------------------------------------------------
# Multi-Dimensional Cartesian IntervalBox{N, T} & Extensional Equality
# ------------------------------------------------------------------------------

struct IntervalBox{N,T} <: AbstractCivicSet{NTuple{N,T}}
    axes::NTuple{N,AbstractCivicInterval{T}}
    label::String
    function IntervalBox{N,T}(axes::NTuple{N,AbstractCivicInterval{T}}, label::AbstractString="") where {N,T}
        lbl = isempty(label) ? join(set_label.(axes), " × ") : String(label)
        return new{N,T}(axes, lbl)
    end
end

IntervalBox(axes::AbstractCivicInterval{T}...; label::AbstractString="") where {T} =
    IntervalBox{length(axes),T}(axes, label)

set_label(B::IntervalBox) = B.label
Base.isempty(B::IntervalBox) = any(isempty, B.axes)
Base.in(pt::NTuple{N,T}, B::IntervalBox{N,T}) where {N,T} = all(i -> pt[i] in B.axes[i], 1:N)
Base.in(pt, B::IntervalBox) = false

IsFinite(::Type{IntervalBox{N,T}}) where {N,T} =
    domain_topology(T) isa DiscreteTopology ? FiniteTrait() : InfiniteTrait()
IsCountable(::Type{IntervalBox{N,T}}) where {N,T<:AbstractFloat} = UncountableTrait()
IsCountable(::Type{IntervalBox}) = CountableTrait()

measure(B::IntervalBox{N,T}) where {N,T} = isempty(B) ? zero(prod(measure, B.axes)) : prod(measure, B.axes)
box_intersect(A::IntervalBox{N,T}, B::IntervalBox{N,T}) where {N,T} =
    IntervalBox{N,T}(ntuple(i -> interval_intersect(A.axes[i], B.axes[i]), N))

function Base.:(==)(A::AbstractCivicInterval{T}, B::AbstractCivicInterval{T}) where {T}
    (isempty(A) && isempty(B)) && return true
    (isempty(A) || isempty(B)) && return false
    if domain_topology(T) isa DiscreteTopology &&
       is_left_bounded(A) && is_right_bounded(A) && is_left_bounded(B) && is_right_bounded(B)
        ha, hb = to_half_open(A), to_half_open(B)
        return ha.start == hb.start && ha.stop == hb.stop
    end
    return is_left_bounded(A) == is_left_bounded(B) && is_right_bounded(A) == is_right_bounded(B) &&
           is_left_closed(A) == is_left_closed(B) && is_right_closed(A) == is_right_closed(B) &&
           (!is_left_bounded(A) || left_endpoint(A) == left_endpoint(B)) &&
           (!is_right_bounded(A) || right_endpoint(A) == right_endpoint(B))
end

function Base.hash(I::AbstractCivicInterval{T}, h::UInt) where {T}
    isempty(I) && return hash((:EmptyCivicInterval, T), h)
    if domain_topology(T) isa DiscreteTopology && is_left_bounded(I) && is_right_bounded(I)
        ho = to_half_open(I)
        return hash((:DiscreteCivicInterval, T, ho.start, ho.stop), h)
    end
    return hash((:CivicInterval, T, is_left_bounded(I), is_right_bounded(I),
                 is_left_closed(I), is_right_closed(I),
                 is_left_bounded(I) ? left_endpoint(I) : nothing,
                 is_right_bounded(I) ? right_endpoint(I) : nothing), h)
end

Base.:(==)(A::IntervalSet{T}, B::IntervalSet{T}) where {T} = A.intervals == B.intervals
Base.hash(S::IntervalSet{T}, h::UInt) where {T} = hash((:IntervalSet, T, S.intervals), h)
Base.:(==)(A::IntervalBox{N,T}, B::IntervalBox{N,T}) where {N,T} = (isempty(A) && isempty(B)) || (A.axes == B.axes)
Base.hash(B::IntervalBox{N,T}, h::UInt) where {N,T} =
    isempty(B) ? hash((:EmptyIntervalBox, N, T), h) : hash((:IntervalBox, N, T, B.axes), h)
