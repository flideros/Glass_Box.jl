# ==============================================================================
# Glass_Box — Phase 1: Subgrade
# Module: FOL.jl
#
# Purpose & Scope:
#   Provides a dual-purpose, two-valued First-Order Logic (FOL) Abstract Syntax
#   Tree (AST) that simultaneously renders human-readable mathematical signage,
#   introspects its own unbound environment dependencies, and executes fast,
#   trait-guarded proofs over CivicSets and CivicFibers.
#
# Mathematical & Architectural Attribution:
#   • Classical Two-Valued First-Order Logic (Elliott Mendelson, 1964):
#     Strict Law of Excluded Middle (Bool: true | false) eliminating three-valued
#     SQL NULL drift across domain invariants.
#   • Civic Algebraic Infrastructure (F# FirstOrderLogic.fs Lineage):
#     Preserves explicit AST representation for UI/audit signage overlays,
#     complete derived truth-functional connectives, and canonical set/mapping
#     law builders.
#   • Stack-Allocated Lexical Scoping & Holy Trait Guards:
#     Uses Tuple-backed arguments, recursive ScopedEnv frames, and IsFinite
#     trait dispatch to prevent unbounded quantification over infinite sets.
#
# Three Simultaneous AST Projections:
#   1. Symbolic Signage (render(φ) -> String):
#      Renders canonical mathematical notation (e.g. "∀r ∈ Booked.(σ(r) = Ready)")
#      directly onto ProvenanceTokens, UIs, and forensic logs.
#   2. Structural Introspection (free_vars(φ) -> Set{Symbol}):
#      Strips locally bound quantifier variables (∀x, ∃x, ∃!x) including
#      shadowed variables to report exact external symbols required in env,
#      enabling pre-flight validate_env and self-configuring UIs.
#   3. Trait-Guarded Execution (evaluate(φ, env) -> Bool):
#      Evaluates short-circuiting logic and single-pass unique existence (∃!),
#      emitting a proof-carrying Valid/Violation result with recursive multi-
#      variable counterexample witnesses via evaluate_with_ledger.
#
# Downstream Consumers:
#   • Phase 2: Structural Fill (Executable Category & Order Axioms)
#   • Phase 3: Reinforcement (Pre/post-condition transaction gates)
#   • Phase 4: Domain Algebras & Autonomous AI Guardrails
# ==============================================================================

export AbstractTerm,
       VarTerm,
       ConstTerm,
       FuncTerm,
       AbstractFormula,
       PredicateAtom,
       EqualityAtom,
       NotFormula,
       AndFormula,
       OrFormula,
       ImpliesFormula,
       ForAllFormula,
       ExistsFormula,
       ExistsUniqueFormula,
       ScopedEnv,
       neg,
       iff,
       xnor,
       nonimplication,
       converse,
       converse_nonimplication,
       nonequivalence,
       member_of,
       subset_formula,
       disjoint_formula,
       domain_restriction_formula,
       closure_formula,
       set_equality_formula,
       injective_formula,
       surjective_formula,
       bijective_formula,
       reflexive_formula,
       symmetric_formula,
       antisymmetric_formula,
       transitive_formula,
       involution_formula,
       render,
       free_vars,
       validate_env,
       substitute,
       evaluate,
       evaluate_with_ledger,
       find_counterexample

# ------------------------------------------------------------------------------
# Zero-Allocation Lexical Scope (Stack-Chained Bindings for ∀ / ∃ / ∃!)
# ------------------------------------------------------------------------------

struct ScopedEnv{P, K, V}
    parent::P
    key::K
    val::V
end

@inline _lookup(env::NamedTuple, k::Symbol)          = getfield(env, k)
@inline _lookup(env::AbstractDict{Symbol}, k::Symbol) = env[k]
@inline _lookup(env::ScopedEnv, k::Symbol)           = env.key === k ? env.val : _lookup(env.parent, k)

# ------------------------------------------------------------------------------
# Terms & Formulas (Stack-Allocated Tuple Arguments)
# ------------------------------------------------------------------------------

abstract type AbstractTerm{S} end

struct VarTerm{S}   <: AbstractTerm{S}; sym::S; end
struct ConstTerm{S} <: AbstractTerm{S}; sym::S; end
struct FuncTerm{S, A<:Tuple} <: AbstractTerm{S}; fn::S; args::A; end
FuncTerm(fn::S, args::AbstractTerm{S}...) where S = FuncTerm(fn, args)

abstract type AbstractFormula{S} end

struct PredicateAtom{S, A<:Tuple} <: AbstractFormula{S}; pred::S; args::A; end
PredicateAtom(pred::S, args::AbstractTerm{S}...) where S = PredicateAtom(pred, args)

struct EqualityAtom{S, L<:AbstractTerm{S}, R<:AbstractTerm{S}} <: AbstractFormula{S}
    lhs::L
    rhs::R
end

struct NotFormula{S, B<:AbstractFormula{S}} <: AbstractFormula{S}
    body::B
end

struct AndFormula{S, L<:AbstractFormula{S}, R<:AbstractFormula{S}} <: AbstractFormula{S}
    lhs::L
    rhs::R
end

struct OrFormula{S, L<:AbstractFormula{S}, R<:AbstractFormula{S}} <: AbstractFormula{S}
    lhs::L
    rhs::R
end

struct ImpliesFormula{S, L<:AbstractFormula{S}, R<:AbstractFormula{S}} <: AbstractFormula{S}
    lhs::L
    rhs::R
end

struct ForAllFormula{S, B<:AbstractFormula{S}} <: AbstractFormula{S}
    var::S
    domain::S
    body::B
end

struct ExistsFormula{S, B<:AbstractFormula{S}} <: AbstractFormula{S}
    var::S
    domain::S
    body::B
end

struct ExistsUniqueFormula{S, B<:AbstractFormula{S}} <: AbstractFormula{S}
    var::S
    domain::S
    body::B
end

# ------------------------------------------------------------------------------
# Complete Derived Truth-Functional Connectives & Canonical Law Builders
# ------------------------------------------------------------------------------

neg(φ::AbstractFormula) = NotFormula(φ)
iff(φ::AbstractFormula, ψ::AbstractFormula) = AndFormula(ImpliesFormula(φ, ψ), ImpliesFormula(ψ, φ))
Base.xor(φ::AbstractFormula, ψ::AbstractFormula)  = AndFormula(OrFormula(φ, ψ), NotFormula(AndFormula(φ, ψ)))
Base.nand(φ::AbstractFormula, ψ::AbstractFormula) = NotFormula(AndFormula(φ, ψ))
Base.nor(φ::AbstractFormula, ψ::AbstractFormula)  = NotFormula(OrFormula(φ, ψ))
xnor(φ::AbstractFormula, ψ::AbstractFormula) = NotFormula(xor(φ, ψ))
nonimplication(φ::AbstractFormula, ψ::AbstractFormula) = AndFormula(φ, neg(ψ))
converse(φ::AbstractFormula, ψ::AbstractFormula) = ImpliesFormula(ψ, φ)
converse_nonimplication(φ::AbstractFormula, ψ::AbstractFormula) = AndFormula(ψ, neg(φ))
nonequivalence(φ::AbstractFormula, ψ::AbstractFormula) = NotFormula(iff(φ, ψ))

member_of(t::AbstractTerm{S}, set_term::AbstractTerm{S}) where S = PredicateAtom(:∈, t, set_term)

subset_formula(A::Symbol, B::Symbol) =
    ForAllFormula(:x, A, member_of(VarTerm(:x), ConstTerm(B)))

disjoint_formula(A::Symbol, B::Symbol) =
    ForAllFormula(:x, A, neg(member_of(VarTerm(:x), ConstTerm(B))))

function domain_restriction_formula(f::Symbol, A::Symbol, B::Symbol)
    x = VarTerm(:x)
    ForAllFormula(:x, A, ImpliesFormula(member_of(x, ConstTerm(A)), member_of(FuncTerm(f, x), ConstTerm(B))))
end

closure_formula(f::Symbol, A::Symbol) = domain_restriction_formula(f, A, A)

function set_equality_formula(A::Symbol, B::Symbol)
    return AndFormula(
        ForAllFormula(:x, A, member_of(VarTerm(:x), ConstTerm(B))),
        ForAllFormula(:y, B, member_of(VarTerm(:y), ConstTerm(A)))
    )
end

function injective_formula(f::Symbol, A::Symbol)
    x, y = VarTerm(:x), VarTerm(:y)
    ForAllFormula(:x, A,
        ForAllFormula(:y, A,
            ImpliesFormula(EqualityAtom(FuncTerm(f, x), FuncTerm(f, y)), EqualityAtom(x, y))))
end

function surjective_formula(f::Symbol, A::Symbol, B::Symbol)
    a, b = VarTerm(:a), VarTerm(:b)
    ForAllFormula(:b, B, ExistsFormula(:a, A, EqualityAtom(FuncTerm(f, a), b)))
end

bijective_formula(f::Symbol, A::Symbol, B::Symbol) =
    AndFormula(injective_formula(f, A), surjective_formula(f, A, B))

reflexive_formula(R::Symbol, A::Symbol) =
    ForAllFormula(:x, A, PredicateAtom(R, VarTerm(:x), VarTerm(:x)))

function symmetric_formula(R::Symbol, A::Symbol)
    x, y = VarTerm(:x), VarTerm(:y)
    ForAllFormula(:x, A, ForAllFormula(:y, A, ImpliesFormula(PredicateAtom(R, x, y), PredicateAtom(R, y, x))))
end

function antisymmetric_formula(R::Symbol, A::Symbol)
    x, y = VarTerm(:x), VarTerm(:y)
    ForAllFormula(:x, A, ForAllFormula(:y, A,
        ImpliesFormula(AndFormula(PredicateAtom(R, x, y), PredicateAtom(R, y, x)), EqualityAtom(x, y))))
end

function transitive_formula(R::Symbol, A::Symbol)
    x, y, z = VarTerm(:x), VarTerm(:y), VarTerm(:z)
    ForAllFormula(:x, A, ForAllFormula(:y, A, ForAllFormula(:z, A,
        ImpliesFormula(AndFormula(PredicateAtom(R, x, y), PredicateAtom(R, y, z)), PredicateAtom(R, x, z)))))
end

involution_formula(f::Symbol, A::Symbol) =
    ForAllFormula(:x, A, EqualityAtom(FuncTerm(f, FuncTerm(f, VarTerm(:x))), VarTerm(:x)))

# ------------------------------------------------------------------------------
# Projection 1: Multiple-Dispatch Symbolic Signage Renderer
# ------------------------------------------------------------------------------

render(t::VarTerm)   = string(t.sym)
render(t::ConstTerm) = string(t.sym)
render(t::FuncTerm)  = "$(t.fn)($(join(map(render, t.args), ", ")))"

render(a::EqualityAtom)  = "$(render(a.lhs)) = $(render(a.rhs))"
render(a::PredicateAtom) = a.pred == :∈ && length(a.args) == 2 ?
"$(render(a.args[1])) ∈ $(render(a.args[2]))" :
    "$(a.pred)($(join(map(render, a.args), ", ")))"

render(f::NotFormula)          = "¬($(render(f.body)))"
render(f::AndFormula)          = "($(render(f.lhs)) ∧ $(render(f.rhs)))"
render(f::OrFormula)           = "($(render(f.lhs)) ∨ $(render(f.rhs)))"
render(f::ImpliesFormula)      = "($(render(f.lhs)) → $(render(f.rhs)))"
render(f::ForAllFormula)       = "∀$(f.var) ∈ $(f.domain).($(render(f.body)))"
render(f::ExistsFormula)       = "∃$(f.var) ∈ $(f.domain).($(render(f.body)))"
render(f::ExistsUniqueFormula) = "∃!$(f.var) ∈ $(f.domain).($(render(f.body)))"

# ------------------------------------------------------------------------------
# Projection 2: AST Structural Introspection & Capture-Avoiding Substitution
# ------------------------------------------------------------------------------

free_vars(t::VarTerm{S}) where S   = Set{S}([t.sym])
free_vars(t::ConstTerm{S}) where S = Set{S}([t.sym])
function free_vars(t::FuncTerm{S}) where S
    vars = Set{S}([t.fn])
    for arg in t.args
        union!(vars, free_vars(arg))
    end
    return vars
end

free_vars(a::EqualityAtom) = union(free_vars(a.lhs), free_vars(a.rhs))
function free_vars(a::PredicateAtom{S}) where S
    vars = a.pred == :∈ ? Set{S}() : Set{S}([a.pred])
    for arg in a.args
        union!(vars, free_vars(arg))
    end
    return vars
end

free_vars(f::NotFormula)     = free_vars(f.body)
free_vars(f::AndFormula)     = union(free_vars(f.lhs), free_vars(f.rhs))
free_vars(f::OrFormula)      = union(free_vars(f.lhs), free_vars(f.rhs))
free_vars(f::ImpliesFormula) = union(free_vars(f.lhs), free_vars(f.rhs))
free_vars(f::Union{ForAllFormula{S}, ExistsFormula{S}, ExistsUniqueFormula{S}}) where S =
    union(Set{S}([f.domain]), setdiff(free_vars(f.body), Set{S}([f.var])))

function validate_env(φ::AbstractFormula{Symbol}, env::Union{NamedTuple, AbstractDict{Symbol}})::Bool
    missing_syms = setdiff(free_vars(φ), Set{Symbol}(keys(env)))
    isempty(missing_syms) || error("Missing required symbols in env: $(collect(missing_syms))")
    return true
end

function _fresh_symbol(base::Symbol, avoid::Set{Symbol})::Symbol
    idx = 1
    cand = Symbol(base, "_", idx)
    while cand in avoid
        idx += 1
        cand = Symbol(base, "_", idx)
    end
    return cand
end

function _substitute_quantifier(Q, f, var::Symbol, rep::AbstractTerm{Symbol})
    f.var === var && return f
    rep_fv = free_vars(rep)
    if f.var in rep_fv
        avoid = union(rep_fv, free_vars(f.body), Set{Symbol}([var, f.var]))
        fresh = _fresh_symbol(f.var, avoid)
        renamed_body = substitute(f.body, f.var, VarTerm(fresh))
        return Q(fresh, f.domain, substitute(renamed_body, var, rep))
    end
    return Q(f.var, f.domain, substitute(f.body, var, rep))
end

substitute(t::VarTerm{S}, var::S, rep::AbstractTerm{S}) where S   = t.sym === var ? rep : t
substitute(t::ConstTerm{S}, ::S, ::AbstractTerm{S}) where S       = t
substitute(t::FuncTerm{S}, var::S, rep::AbstractTerm{S}) where S  =
    FuncTerm(t.fn, map(a -> substitute(a, var, rep), t.args))

substitute(a::EqualityAtom{S}, var::S, rep::AbstractTerm{S}) where S =
    EqualityAtom(substitute(a.lhs, var, rep), substitute(a.rhs, var, rep))
substitute(a::PredicateAtom{S}, var::S, rep::AbstractTerm{S}) where S =
    PredicateAtom(a.pred, map(arg -> substitute(arg, var, rep), a.args))

substitute(f::NotFormula{S}, var::S, rep::AbstractTerm{S}) where S     = NotFormula(substitute(f.body, var, rep))
substitute(f::AndFormula{S}, var::S, rep::AbstractTerm{S}) where S     = AndFormula(substitute(f.lhs, var, rep), substitute(f.rhs, var, rep))
substitute(f::OrFormula{S}, var::S, rep::AbstractTerm{S}) where S      = OrFormula(substitute(f.lhs, var, rep), substitute(f.rhs, var, rep))
substitute(f::ImpliesFormula{S}, var::S, rep::AbstractTerm{S}) where S = ImpliesFormula(substitute(f.lhs, var, rep), substitute(f.rhs, var, rep))

substitute(f::ForAllFormula{Symbol}, var::Symbol, rep::AbstractTerm{Symbol})       = _substitute_quantifier(ForAllFormula, f, var, rep)
substitute(f::ExistsFormula{Symbol}, var::Symbol, rep::AbstractTerm{Symbol})       = _substitute_quantifier(ExistsFormula, f, var, rep)
substitute(f::ExistsUniqueFormula{Symbol}, var::Symbol, rep::AbstractTerm{Symbol}) = _substitute_quantifier(ExistsUniqueFormula, f, var, rep)

# ------------------------------------------------------------------------------
# Projection 3: Trait-Guarded Two-Valued Evaluator & Proof-Carrying Execution
# ------------------------------------------------------------------------------

@inline eval_term(t::VarTerm, env)   = _lookup(env, t.sym)
@inline eval_term(t::ConstTerm, env) = _lookup(env, t.sym)
@inline eval_term(t::FuncTerm, env)  = _lookup(env, t.fn)(map(a -> eval_term(a, env), t.args)...)

@inline evaluate(a::EqualityAtom, env) = eval_term(a.lhs, env) == eval_term(a.rhs, env)
@inline function evaluate(a::PredicateAtom, env)
    vals = map(arg -> eval_term(arg, env), a.args)
    return a.pred == :∈ ? (vals[1] in vals[2]) : _lookup(env, a.pred)(vals...)
end

@inline evaluate(f::NotFormula, env)     = !evaluate(f.body, env)
@inline evaluate(f::AndFormula, env)     = evaluate(f.lhs, env) && evaluate(f.rhs, env)
@inline evaluate(f::OrFormula, env)      = evaluate(f.lhs, env) || evaluate(f.rhs, env)
@inline evaluate(f::ImpliesFormula, env) = !evaluate(f.lhs, env) || evaluate(f.rhs, env)

@inline function evaluate(f::ForAllFormula, env)
    dom = _lookup(env, f.domain)
    return _eval_forall(IsFinite(typeof(dom)), f, dom, env)
end
@inline _eval_forall(::FiniteTrait, f, dom, env) =
    all(val -> evaluate(f.body, ScopedEnv(env, f.var, val)), dom)
_eval_forall(::InfiniteTrait, f, dom, env) =
    error("Safety Guard: Cannot evaluate ∀$(f.var) over infinite set :$(f.domain)")

@inline function evaluate(f::ExistsFormula, env)
    dom = _lookup(env, f.domain)
    return _eval_exists(IsFinite(typeof(dom)), f, dom, env)
end
@inline _eval_exists(::FiniteTrait, f, dom, env) =
    any(val -> evaluate(f.body, ScopedEnv(env, f.var, val)), dom)
_eval_exists(::InfiniteTrait, f, dom, env) =
    error("Safety Guard: Cannot evaluate ∃$(f.var) over infinite set :$(f.domain)")

@inline function evaluate(f::ExistsUniqueFormula, env)
    dom = _lookup(env, f.domain)
    return _eval_exists_unique(IsFinite(typeof(dom)), f, dom, env)
end
@inline function _eval_exists_unique(::FiniteTrait, f, dom, env)
    matches = 0
    for val in dom
        if evaluate(f.body, ScopedEnv(env, f.var, val))
            matches += 1
            matches > 1 && return false
        end
    end
    return matches == 1
end
_eval_exists_unique(::InfiniteTrait, f, dom, env) =
    error("Safety Guard: Cannot evaluate ∃!$(f.var) over infinite set :$(f.domain)")

function find_counterexample(φ::ForAllFormula, env)::Union{String, Nothing}
    dom = _lookup(env, φ.domain)
    IsFinite(typeof(dom)) isa FiniteTrait || return nothing
    for val in dom
        sub_env = ScopedEnv(env, φ.var, val)
        if !evaluate(φ.body, sub_env)
            inner_witness = find_counterexample(φ.body, sub_env)
            return inner_witness === nothing ? "$(φ.var) = $(val)" : "$(φ.var) = $(val), $(inner_witness)"
        end
    end
    return nothing
end

function find_counterexample(φ::AndFormula, env)::Union{String, Nothing}
    if !evaluate(φ.lhs, env)
        return find_counterexample(φ.lhs, env)
        elseif !evaluate(φ.rhs, env)
        return find_counterexample(φ.rhs, env)
    end
    return nothing
end

find_counterexample(::AbstractFormula, _) = nothing

function evaluate_with_ledger(
    φ::AbstractFormula{Symbol},
    env::Union{NamedTuple, AbstractDict{Symbol}};
    ledger::AbstractLedger = ActiveLedger(),
    parents::Vector{UInt64} = UInt64[],
    code::Symbol = :FOLInvariantViolation,
    note::String = ""
    )::CivicResult{Bool}
validate_env(φ, env)
sig = render(φ)
passed = evaluate(φ, env)
if passed
    msg = isempty(note) ? "Verified FOL invariant" : note
    tid = record!(ledger; source=:FOL, operation=:evaluate, status=:Valid,
                  parents=parents, signage=sig, note=msg)
    return Valid(true, tid)
else
    witness = find_counterexample(φ, env)
    base_msg = isempty(note) ? "Invariant failed" : note
    msg = witness === nothing ? base_msg : "$(base_msg) (counterexample: $(witness))"
    vid = record!(ledger; source=:FOL, operation=:evaluate, status=:Violation,
                  parents=parents, signage=sig, note=msg)
    return Violation(code, msg, sig, vid)
end
end

# ------------------------------------------------------------------------------
# Pretty-Printers (Base.show — Automatic Symbolic Signage Display)
# ------------------------------------------------------------------------------

Base.show(io::IO, t::AbstractTerm)    = print(io, render(t))
Base.show(io::IO, φ::AbstractFormula) = print(io, "FOL($(render(φ)))")
