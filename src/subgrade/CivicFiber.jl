# ==============================================================================
# Glass_Box — Phase 1: Subgrade
# Module: CivicFiber.jl
#
# Purpose & Scope:
#   Provides external attribute projections (π : E → B) equipping immutable
#   base domain symbols (b ∈ B) with typed attributes (v ∈ V) without mutating
#   base elements or bloating set-theoretic intersections.
#
# Mathematical & Architectural Attribution:
#   • Fiber Bundles & External Projections (Saunders Mac Lane & Ieke Moerdijk,
#     Sheaves in Geometry and Logic, 1992):
#     Models entity properties as external projection maps rather than mutable
#     object fields, enabling arbitrary multi-fiber attachment (F₁, F₂, ...)
#     over a shared base space B as well as domain-restricted sections (π|_S).
#   • Civic Algebraic Infrastructure (F# & Julia Subgrade Lineage):
#     Preserves value purity on base identifiers while separating storage
#     layout from projection semantics across uniform, dense, sparse, computed,
#     coproduct, and domain-restricted regimes.
#
# Six Generic Fiber Representations & Practical Bounds:
#   1. ConstantFiber{B, V}           [Uniform ∀b ∈ B | O(1) scalar storage]
#      Returns a single constant val::V for every base element—ideal for
#      property-wide policies, flat promotional multipliers, and baseline
#      initialization states. Calling `set_fiber` auto-promotes cleanly to
#      DictFiber (sparse) or IndexedFiber (when `universe` is supplied).
#   2. IndexedFiber{B, V}            [~250 to 10,000,000+ items]
#      Contiguous cache-aligned Vector{V} indexed 1-to-1 with carrier universe
#      U, pairing directly with BitCivicSet{B} for sub-microsecond lookups.
#   3. DictFiber{B, V}               [0 to ~250 overrides | or dynamic open sets]
#      Sparse hash map Dict{B, V} with optional fallback default—ideal for
#      rare exceptions across large universes or open-ended dynamic entities.
#   4. DerivedFiber{B, V, Fn}        [Computed on demand | 0 bytes storage]
#      Pure functional projection fn(b) (including fiber composition g ∘ F and
#      pairing ⟨F₁, F₂⟩), eliminating duplicate state columns that could drift.
#   5. PiecewiseFiber{B, V, Fs}      [2 to ~24 child fibers | zero-copy coproduct]
#      Routes lookups across a flattened tuple of typed child fibers using
#      first-match `has_fiber_key` precedence, pairing natively with
#      `CompositeCivicSet` for multi-universe bundles.
#   6. RestrictedFiber{B, V, F, S}   [Domain-scoped projection π|_S]
#      Constrains a fiber's valid domain to an explicit `AbstractCivicSet` S
#      (including `CompositeCivicSet`), preserving exact `has_fiber_key`
#      boundaries for safe `where_fiber` pullbacks and layered overrides.
#
# Architectural Design Invariants & Boundary Contracts:
#   1. Value Purity on Base Sets: Base elements b ∈ B remain lightweight
#      immutable handles; fibers attach externally.
#   2. Copy-On-Write Immutability & State-Bearing Mutations: Transitions
#      (`set_fiber`, `promote_indexed`) never mutate existing snapshots in place.
#      Mutations are intentionally restricted to state-bearing fibers
#      (`ConstantFiber`, `IndexedFiber`, `DictFiber`, `PiecewiseFiber`)—not
#      computed (`DerivedFiber`) or view-only (`RestrictedFiber`) projections.
#   3. Domain-Guarded Pullbacks & Precedence: `has_fiber_key(F, b)` introspects
#      defined domains without throwing exceptions, ensuring `where_fiber`
#      returns `false` on out-of-domain keys. Because `DerivedFiber` has no
#      stored key set (`has_fiber_key == true` for all `b::B`), wrap it with
#      `restrict_fiber` before placing it ahead of other children in a
#      `PiecewiseFiber`.
#   4. Concrete Closure Specialization: Bridge constructors (`where_fiber`,
#      `compose_fibers`, `pair_fibers`) preserve concrete callable types `Fn`
#      so inner loops inline completely without `Function` boxing.
#
# Downstream Consumers:
#   • Phase 1: FOL.jl (fibers bind directly into `FuncTerm` via callable `F(b)`)
#   • Phase 2: Structural Fill (Bags/Multisets, Dependent IndexedProducts & Partitions)
#   • Phase 4: Domain Algebras (RoomType κ, Readiness σ, QC moisture, Margins)
# ==============================================================================

export AbstractCivicFiber,
       ConstantFiber,
       IndexedFiber,
       DictFiber,
       DerivedFiber,
       PiecewiseFiber,
       RestrictedFiber,
       has_fiber_key,
       fiber_at,
       set_fiber,
       promote_indexed,
       where_fiber,
       compose_fibers,
       pair_fibers,
       restrict_fiber

# ------------------------------------------------------------------------------
# Abstract Fiber Root, Domain Introspection & Callable Functor Contract
# ------------------------------------------------------------------------------

abstract type AbstractCivicFiber{B, V} end

has_fiber_key(::AbstractCivicFiber{B, V}, ::B) where {B, V} = true
has_fiber_key(::AbstractCivicFiber, _) = false

fiber_at(F::AbstractCivicFiber{B, V}, ::B) where {B, V} =
    error("$(typeof(F)) must implement fiber_at(F, b::B)")

@inline (F::AbstractCivicFiber{B, V})(b::B) where {B, V} = fiber_at(F, b)

_fiber_name(F::AbstractCivicFiber, default::String = "F") =
    hasfield(typeof(F), :label) && !isempty(F.label) ? F.label : default

# ------------------------------------------------------------------------------
# Six Generic Fiber Representations
# ------------------------------------------------------------------------------

struct ConstantFiber{B, V} <: AbstractCivicFiber{B, V}
    val::V
    label::String
end

ConstantFiber{B, V}(val::V; label::String = "") where {B, V} = ConstantFiber{B, V}(val, label)
ConstantFiber(val::V; label::String = "") where V = ConstantFiber{Any, V}(val, label)

@inline fiber_at(F::ConstantFiber{B, V}, ::B) where {B, V} = F.val

struct IndexedFiber{B, V} <: AbstractCivicFiber{B, V}
    universe::Vector{B}
    index_map::Dict{B, Int}
    values::Vector{V}
    label::String

    function IndexedFiber{B, V}(
        universe::Vector{B},
        index_map::Dict{B, Int},
        values::Vector{V},
        label::String = ""
        ) where {B, V}
    length(universe) == length(values) ||
        throw(DimensionMismatch("Universe length ($(length(universe))) must match values ($(length(values)))"))
    new{B, V}(copy(universe), copy(index_map), copy(values), label)
    end

    global function _unchecked_indexedfiber(
        universe::Vector{B},
        index_map::Dict{B, Int},
        values::Vector{V},
        label::String = ""
        ) where {B, V}
    new{B, V}(universe, index_map, values, label)
    end
end

function IndexedFiber{B, V}(universe::Vector{B}, values::Vector{V}; label::String = "") where {B, V}
    length(universe) == length(values) ||
        throw(DimensionMismatch("Universe length ($(length(universe))) must match values ($(length(values)))"))
    allunique(universe) || throw(ArgumentError("Carrier universe must contain unique elements"))
    u_copy = copy(universe)
    idx_map = Dict{B, Int}(b => i for (i, b) in enumerate(u_copy))
        return _unchecked_indexedfiber(u_copy, idx_map, copy(values), label)
    end

    IndexedFiber(universe::Vector{B}, values::Vector{V}; label::String = "") where {B, V} =
        IndexedFiber{B, V}(universe, values; label=label)

@inline has_fiber_key(F::IndexedFiber{B, V}, b::B) where {B, V} = haskey(F.index_map, b)

@inline function fiber_at(F::IndexedFiber{B, V}, b::B) where {B, V}
    idx = get(F.index_map, b, 0)
    idx == 0 && throw(KeyError(b))
    return F.values[idx]
end

struct DictFiber{B, V} <: AbstractCivicFiber{B, V}
    map::Dict{B, V}
    default::Union{V, Nothing}
    has_default::Bool
    label::String
end

DictFiber{B, V}(m::Dict{B, V}; label::String = "") where {B, V} =
    DictFiber{B, V}(copy(m), nothing, false, label)
DictFiber{B, V}(m::Dict{B, V}, default::V; label::String = "") where {B, V} =
    DictFiber{B, V}(copy(m), default, true, label)
DictFiber(m::Dict{B, V}; label::String = "") where {B, V} =
    DictFiber{B, V}(m; label=label)
DictFiber(m::Dict{B, V}, default::V; label::String = "") where {B, V} =
    DictFiber{B, V}(m, default; label=label)

@inline has_fiber_key(F::DictFiber{B, V}, b::B) where {B, V} = F.has_default || haskey(F.map, b)

@inline function fiber_at(F::DictFiber{B, V}, b::B) where {B, V}
    if haskey(F.map, b)
        return F.map[b]
    elseif F.has_default
        return F.default::V
    else
        throw(KeyError(b))
    end
end

struct DerivedFiber{B, V, Fn} <: AbstractCivicFiber{B, V}
    fn::Fn
    label::String
end

DerivedFiber{B, V}(fn::Fn; label::String = "") where {B, V, Fn} = DerivedFiber{B, V, Fn}(fn, label)
@inline fiber_at(F::DerivedFiber{B, V}, b::B) where {B, V} = F.fn(b)::V

struct PiecewiseFiber{B, V, Fs<:Tuple} <: AbstractCivicFiber{B, V}
    fibers::Fs
    label::String
end

function PiecewiseFiber{B, V}(fibers::Tuple; label::String = "") where {B, V}
    all(f -> f isa AbstractCivicFiber, fibers) ||
        throw(ArgumentError("All children of PiecewiseFiber must subtype AbstractCivicFiber"))
    flat = Tuple(Iterators.flatten(f isa PiecewiseFiber ? f.fibers : (f,) for f in fibers))
    return PiecewiseFiber{B, V, typeof(flat)}(flat, label)
end

function PiecewiseFiber(fibers::Tuple; label::String = "")
    all(f -> f isa AbstractCivicFiber, fibers) ||
        throw(ArgumentError("All children of PiecewiseFiber must subtype AbstractCivicFiber"))
    flat = Tuple(Iterators.flatten(f isa PiecewiseFiber ? f.fibers : (f,) for f in fibers))
    B_common = promote_type((typeof(f).parameters[1] for f in flat)...)
    V_common = promote_type((typeof(f).parameters[2] for f in flat)...)
    return PiecewiseFiber{B_common, V_common, typeof(flat)}(flat, label)
end

@inline has_fiber_key(F::PiecewiseFiber{B, V}, b::B) where {B, V} = any(f -> has_fiber_key(f, b), F.fibers)

@inline function fiber_at(F::PiecewiseFiber{B, V}, b::B) where {B, V}
    for f in F.fibers
        if has_fiber_key(f, b)
            return f(b)::V
        end
    end
    throw(KeyError(b))
end

struct RestrictedFiber{B, V, F<:AbstractCivicFiber{B, V}, S<:AbstractCivicSet} <: AbstractCivicFiber{B, V}
    fiber::F
    domain::S
    label::String
end

@inline has_fiber_key(R::RestrictedFiber{B, V}, b::B) where {B, V} =
    (b ∈ R.domain) && has_fiber_key(R.fiber, b)

@inline function fiber_at(R::RestrictedFiber{B, V}, b::B) where {B, V}
    b ∈ R.domain || throw(DomainError(b, "Element $b lies outside restricted fiber domain"))
    return R.fiber(b)
end

# ------------------------------------------------------------------------------
# Copy-On-Write Fiber State Transitions & Promotion
# ------------------------------------------------------------------------------

function set_fiber(
    F::ConstantFiber{B, V},
    b::B,
    new_val::V;
    universe::Union{Vector{B}, Nothing} = nothing,
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[],
    note::String = ""
) where {B, V}
    if universe !== nothing
        return promote_indexed(F, universe, b, new_val; ledger=ledger, parents=parents)
    end
    fname = _fiber_name(F, "ConstantFiber")
    next_fiber = DictFiber{B, V}(Dict{B, V}(b => new_val), F.val, true, F.label)
    msg = isempty(note) ? "Promoted $fname from ConstantFiber to DictFiber with $b => $new_val" : note
    tid = record!(ledger; source=:CivicFiber, operation=:set_fiber, parents=parents,
                  signage="$(fname)'($b) = $new_val", note=msg)
    return Valid(next_fiber, tid)
end

function set_fiber(
    F::IndexedFiber{B, V},
    b::B,
    new_val::V;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[],
    note::String = ""
) where {B, V}
    idx = get(F.index_map, b, 0)
    idx == 0 && throw(KeyError(b))

    fname = _fiber_name(F, "IndexedFiber")
    new_vals = copy(F.values)
    new_vals[idx] = new_val
    next_fiber = _unchecked_indexedfiber(F.universe, F.index_map, new_vals, F.label)

    msg = isempty(note) ? "Updated $fname($b) -> $new_val" : note
    tid = record!(ledger; source=:CivicFiber, operation=:set_fiber, parents=parents,
                  signage="$(fname)'($b) = $new_val", note=msg)
    return Valid(next_fiber, tid)
end


function set_fiber(
    F::DictFiber{B, V},
    b::B,
    new_val::V;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[],
    note::String = ""
) where {B, V}
    fname = _fiber_name(F, "DictFiber")
    new_map = copy(F.map)
    new_map[b] = new_val
    next_fiber = DictFiber{B, V}(new_map, F.default, F.has_default, F.label)

    msg = isempty(note) ? "Updated $fname($b) -> $new_val" : note
    tid = record!(ledger; source=:CivicFiber, operation=:set_fiber, parents=parents,
                  signage="$(fname)'($b) = $new_val", note=msg)
    return Valid(next_fiber, tid)
end

function set_fiber(
    F::PiecewiseFiber{B, V},
    b::B,
    new_val::V;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[],
    note::String = ""
) where {B, V}
    for (i, child) in enumerate(F.fibers)
        if has_fiber_key(child, b)
            child_res = set_fiber(child, b, new_val; ledger=ledger, parents=parents, note=note)
            updated_tuple = ntuple(j -> j == i ? child_res.value : F.fibers[j], length(F.fibers))
            next_pw = PiecewiseFiber{B, V}(updated_tuple; label=F.label)
            return Valid(next_pw, child_res.token_id)
        end
    end
    throw(KeyError(b))
end

function promote_indexed(
    F::ConstantFiber{B, V},
    universe::Vector{B},
    b::B,
    new_val::V;
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[]
) where {B, V}
    allunique(universe) || throw(ArgumentError("Carrier universe must contain unique elements"))
    u_copy = copy(universe)
    idx_map = Dict{B, Int}(u => i for (i, u) in enumerate(u_copy))
    idx = get(idx_map, b, 0)
    idx == 0 && throw(KeyError(b))

    fname = _fiber_name(F, "ConstantFiber")
    vals = V[F.val for _ in u_copy]
    vals[idx] = new_val
    next_fiber = _unchecked_indexedfiber(u_copy, idx_map, vals, F.label)

    tid = record!(ledger; source=:CivicFiber, operation=:promote_indexed, parents=parents,
                  signage="Promote($fname: $(F.val) -> Indexed, $b => $new_val)",
                  note="Promoted $fname from ConstantFiber to IndexedFiber on $b")
    return Valid(next_fiber, tid)
end


# ------------------------------------------------------------------------------
# Algebraic Fiber Combinators & Subgrade Bridges
# ------------------------------------------------------------------------------

function where_fiber(F::AbstractCivicFiber{B, V}, pred::P; label::String = "") where {B, V, P}
    fname = _fiber_name(F, "F")
    lbl = isempty(label) ? "pred($fname(b))" : label
    filter_fn = b -> has_fiber_key(F, b) && (pred(F(b))::Bool)
    return PredicateSet{B, typeof(filter_fn)}(filter_fn, lbl)
end

function compose_fibers(g::G, F::AbstractCivicFiber{B, V}, ::Type{W} = Any; label::String = "") where {B, V, W, G}
    fname = _fiber_name(F, "F")
    lbl = isempty(label) ? "g ∘ $fname" : label
    comp_fn = b -> g(F(b))
    return DerivedFiber{B, W, typeof(comp_fn)}(comp_fn, lbl)
end

function pair_fibers(F1::AbstractCivicFiber{B, V1}, F2::AbstractCivicFiber{B, V2}; label::String = "") where {B, V1, V2}
    n1, n2 = _fiber_name(F1, "F1"), _fiber_name(F2, "F2")
    lbl = isempty(label) ? "⟨$n1, $n2⟩" : label
    pair_fn = b -> (F1(b), F2(b))
    return DerivedFiber{B, Tuple{V1, V2}, typeof(pair_fn)}(pair_fn, lbl)
end

function restrict_fiber(F::AbstractCivicFiber{B, V}, domain_subset::AbstractCivicSet; label::String = "") where {B, V}
    fname = _fiber_name(F, "F")
    dname = _operand_name(domain_subset)
    lbl = isempty(label) ? "$fname|$dname" : label
    return RestrictedFiber{B, V, typeof(F), typeof(domain_subset)}(F, domain_subset, lbl)
end

# ------------------------------------------------------------------------------
# Pretty-Printers (Base.show)
# ------------------------------------------------------------------------------

function Base.show(io::IO, F::ConstantFiber{B, V}) where {B, V}
    name = isempty(F.label) ? "ConstantFiber{$B, $V}" : F.label
    print(io, "$name(∀b -> $(F.val))")
end

function Base.show(io::IO, F::IndexedFiber{B, V}) where {B, V}
    name = isempty(F.label) ? "IndexedFiber{$B, $V}" : F.label
    print(io, "$name(|U|=$(length(F.universe)))")
end

function Base.show(io::IO, F::DictFiber{B, V}) where {B, V}
    name = isempty(F.label) ? "DictFiber{$B, $V}" : F.label
    def_str = F.has_default ? ", default=$(F.default)" : ""
    print(io, "$name(entries=$(length(F.map))$def_str)")
end

function Base.show(io::IO, F::DerivedFiber{B, V}) where {B, V}
    name = isempty(F.label) ? "DerivedFiber{$B, $V}" : F.label
    print(io, "$name(computed)")
end

function Base.show(io::IO, F::PiecewiseFiber{B, V}) where {B, V}
    name = isempty(F.label) ? "PiecewiseFiber{$B, $V}" : F.label
    print(io, "$name(children=$(length(F.fibers)))")
end

function Base.show(io::IO, R::RestrictedFiber{B, V}) where {B, V}
    name = isempty(R.label) ? "RestrictedFiber{$B, $V}" : R.label
    print(io, "$name(domain=$(_operand_name(R.domain)))")
end
