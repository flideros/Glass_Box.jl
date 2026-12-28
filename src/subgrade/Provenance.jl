# ==============================================================================
# Glass_Box — Phase 1: Subgrade
# Module: Provenance.jl
#
# Purpose & Scope:
#   Provides the forensic causal DAG ledger and three-track railroad execution
#   substrate for the Glass_Box Symbolic Domain Kernel. Records every live
#   algebraic operation, invariant check, and state transition as an immutable,
#   self-citing ProvenanceToken carrying frozen mathematical signage.
#
# Mathematical & Architectural Attribution:
#   • W3C PROV Causal Lineage Model (Entity–Activity–Agent Directed Acyclic Graph):
#     Models operational history as an append-only, acyclic causal graph where
#     derived tokens reference direct parent token IDs in O(1) space.
#   • Civic Algebraic Infrastructure (F# Primitives Ordinance Lineage):
#     Preserves monotonic topological depth (Step = 1 for root claims;
#     Step = 1 + max(parent.step) for derived steps), canonical Step-1 origin
#     extraction (root_sources / GetStepOneProvenance), UTC chronology, and
#     human-narratable signage descriptions (describe / lineage_trail).
#   • Three-Track Railroad Algebra (Monadic & Applicative Error/Advisory Handling):
#     Generalizes binary Railway-Oriented Programming (Wlaschin) into a
#     three-track coproduct CivicResult{T} = Union{Valid{T}, Warning{T}, Violation}
#     separating hard conservation axioms from soft operational thresholds.
#
# Architectural Design Invariants & Boundary Contracts:
#   1. Strict Immutability: ProvenanceToken records defensively copy `parents`
#      upon creation; causal edges strictly satisfy `pid < tok.id` (acyclic
#      topological order) and `tok.timestamp >= parent.timestamp` (UTC chronology).
#   2. Operation-Boundary Emission: Emits 1 token per algebraic operation
#      (set combinator, fiber update, FOL evaluation), never per iterated item.
#   3. Three-Track Fidelity: Hard invariant failures emit `Violation` and halt
#      with zero partial state committed; soft threshold crossings emit `Warning`
#      and propagate forward via `and_then` / variadic `combine_results`.
#   4. Verified NDJSON Round-Trip: `export_ndjson` and `import_ndjson` form a
#      lossless, DAG-verified serialization boundary for external replay.
# ==============================================================================

using Dates
using JSON

export ProvenanceToken,
       AbstractLedger,
       ActiveLedger,
       NullLedger,
       record!,
       describe,
       root_sources,
       lineage_trail,
       tokens_by_status,
       verify_dag,
       export_ndjson,
       import_ndjson,
       print_ledger,
       Valid,
       Warning,
       Violation,
       CivicResult,
       and_then,
       combine_results

# ------------------------------------------------------------------------------
# Immutable ProvenanceToken (4-Cluster Expressive Schema)
# ------------------------------------------------------------------------------

struct ProvenanceToken
    id::UInt64
    epoch_id::Symbol
    timestamp::DateTime
    source::Symbol
    operation::Symbol
    status::Symbol
    step::Int
    parents::Vector{UInt64}
    signage::String
    note::String

    function ProvenanceToken(
        id::UInt64,
        epoch_id::Symbol,
        timestamp::DateTime,
        source::Symbol,
        operation::Symbol,
        status::Symbol,
        step::Int,
        parents::Vector{UInt64},
        signage::String,
        note::String
    )
        new(id, epoch_id, timestamp, source, operation, status, step, copy(parents), signage, note)
    end
end

function describe(p::ProvenanceToken)::String
    ts = Dates.format(p.timestamp, "yyyy-mm-ddTHH:MM:SSZ")
    return "[Token #$(p.id) | $(p.epoch_id) | $(ts)] $(p.source).$(p.operation) -> $(p.status) " *
           "(Step $(p.step), Parents: $(p.parents)) | Signage: $(p.signage) — $(p.note)"
end

# ------------------------------------------------------------------------------
# Ledger Modes: ActiveLedger (Default) vs. NullLedger (Speculative Fast Path)
# ------------------------------------------------------------------------------

abstract type AbstractLedger end

struct NullLedger <: AbstractLedger end

mutable struct ActiveLedger{C<:Function, S<:Union{IO, Nothing}} <: AbstractLedger
    epoch_id::Symbol
    next_id::UInt64
    tokens::Dict{UInt64, ProvenanceToken}
    ordered_ids::Vector{UInt64}
    clock::C
    io::S
end

function ActiveLedger(
    epoch_id::Symbol = :DefaultEpoch;
    clock::C = () -> Dates.now(Dates.UTC),
    io::S = nothing
) where {C<:Function, S<:Union{IO, Nothing}}
    return ActiveLedger{C, S}(epoch_id, UInt64(1), Dict{UInt64, ProvenanceToken}(), UInt64[], clock, io)
end

@inline record!(::NullLedger; kwargs...) = UInt64(0)

function record!(
    ledger::ActiveLedger;
    source::Symbol,
    operation::Symbol,
    status::Symbol = :Valid,
    parents::Vector{UInt64} = UInt64[],
    signage::String = "",
    note::String = ""
)::UInt64
    status in (:Valid, :Warning, :Violation) ||
        throw(ArgumentError("Invalid token status :$status (expected :Valid, :Warning, or :Violation)"))

    valid_parents = filter(!=(UInt64(0)), parents)
    max_parent_step = 0
    for pid in valid_parents
        haskey(ledger.tokens, pid) || throw(KeyError("Unknown parent token ID #$pid in ledger"))
        max_parent_step = max(max_parent_step, ledger.tokens[pid].step)
    end

    id = ledger.next_id
    ledger.next_id += UInt64(1)

    tok = ProvenanceToken(
        id,
        ledger.epoch_id,
        ledger.clock(),
        source,
        operation,
        status,
        max_parent_step + 1,
        valid_parents,
        signage,
        note
    )

    ledger.tokens[id] = tok
    push!(ledger.ordered_ids, id)

    if ledger.io !== nothing
        println(ledger.io, _token_to_json(tok))
        flush(ledger.io)
    end

    return id
end

# ------------------------------------------------------------------------------
# Causal DAG Introspection, Verification & Portable NDJSON Round-Trip
# ------------------------------------------------------------------------------

function root_sources(ledger::ActiveLedger, token_id::UInt64)::Vector{ProvenanceToken}
    haskey(ledger.tokens, token_id) || throw(KeyError("Unknown token ID #$token_id"))
    roots = ProvenanceToken[]
    visited = Set{UInt64}()

    function walk(id::UInt64)
        id in visited && return
        push!(visited, id)
        tok = ledger.tokens[id]
        if tok.step == 1 || isempty(tok.parents)
            push!(roots, tok)
        else
            for pid in tok.parents
                walk(pid)
            end
        end
    end

    walk(token_id)
    return roots
end

function lineage_trail(ledger::ActiveLedger, token_id::UInt64, indent::Int = 0; max_depth::Int = 32)::String
    haskey(ledger.tokens, token_id) || throw(KeyError("Unknown token ID #$token_id"))
    tok = ledger.tokens[token_id]
    pad = repeat("  ", indent)
    line = "$(pad)• [Step $(tok.step) | $(tok.status)] #$(tok.id) $(tok.source).$(tok.operation): $(tok.note) [$(tok.signage)]"
    isempty(tok.parents) && return line
    if indent >= max_depth
        return "$(line)\n$(pad)  • ... [lineage truncated at max_depth=$max_depth]"
    end
    sublines = [lineage_trail(ledger, pid, indent + 1; max_depth=max_depth) for pid in tok.parents]
    return join([line; sublines], "\n")
end

function tokens_by_status(ledger::ActiveLedger, status::Symbol)::Vector{ProvenanceToken}
    return [ledger.tokens[id] for id in ledger.ordered_ids if ledger.tokens[id].status == status]
end

function verify_dag(ledger::ActiveLedger; check_timestamps::Bool = true)::Bool
    length(ledger.ordered_ids) == length(ledger.tokens) ||
        error("DAG Integrity Violation: ordered_ids count ($(length(ledger.ordered_ids))) != tokens count ($(length(ledger.tokens)))")

    prev_id = UInt64(0)
    for id in ledger.ordered_ids
        haskey(ledger.tokens, id) || error("DAG Integrity Violation: Missing token #$id referenced in ordered_ids")
        id > prev_id || error("DAG Integrity Violation: Non-monotonic token ID order (#$id after #$prev_id)")
        prev_id = id

        tok = ledger.tokens[id]
        tok.id == id || error("DAG Integrity Violation: Key #$id does not match token.id #$(tok.id)")

        if isempty(tok.parents)
            tok.step == 1 || error("DAG Integrity Violation: Root token #$id has step $(tok.step) != 1")
        else
            max_p = 0
            for pid in tok.parents
                haskey(ledger.tokens, pid) || error("DAG Integrity Violation: Token #$id references missing parent #$pid")
                pid < tok.id || error("DAG Integrity Violation: Causal cycle or forward reference (#$pid >= #$id)")
                parent_tok = ledger.tokens[pid]
                if check_timestamps && tok.timestamp < parent_tok.timestamp
                    error("DAG Integrity Violation: Token #$id timestamp ($(tok.timestamp)) precedes parent #$pid ($(parent_tok.timestamp))")
                end
                max_p = max(max_p, parent_tok.step)
            end
            tok.step == max_p + 1 || error("DAG Integrity Violation: Token #$id step $(tok.step) != $(max_p + 1)")
        end
    end
    return true
end

function _token_to_json(tok::ProvenanceToken)::String
    payload = (
        id = tok.id,
        epoch_id = String(tok.epoch_id),
        timestamp = Dates.format(tok.timestamp, "yyyy-mm-ddTHH:MM:SS.sssZ"),
        source = String(tok.source),
        operation = String(tok.operation),
        status = String(tok.status),
        step = tok.step,
        parents = tok.parents,
        signage = tok.signage,
        note = tok.note
    )
    return JSON.json(payload)
end

function export_ndjson(ledger::ActiveLedger)::String
    return join([_token_to_json(ledger.tokens[id]) for id in ledger.ordered_ids], "\n")
end

function import_ndjson(raw::AbstractString; verify::Bool = true)::ActiveLedger
    lines = filter(!isempty, strip.(split(raw, "\n")))
    epoch = isempty(lines) ? :ImportedEpoch : Symbol(JSON.parse(lines[1])["epoch_id"])
    ledger = ActiveLedger(epoch)
    max_id = UInt64(0)

    for line in lines
        obj = JSON.parse(line)
        id = UInt64(obj["id"])
        ts_str = replace(String(obj["timestamp"]), r"Z$" => "")
        ts = DateTime(ts_str, dateformat"yyyy-mm-ddTHH:MM:SS.sss")
        parents = UInt64[UInt64(p) for p in obj["parents"]]
        tok = ProvenanceToken(
            id,
            Symbol(obj["epoch_id"]),
            ts,
            Symbol(obj["source"]),
            Symbol(obj["operation"]),
            Symbol(obj["status"]),
            Int(obj["step"]),
            parents,
            String(obj["signage"]),
            String(obj["note"])
        )
        ledger.tokens[id] = tok
        push!(ledger.ordered_ids, id)
        max_id = max(max_id, id)
    end
    ledger.next_id = max_id + UInt64(1)
    verify && verify_dag(ledger)
    return ledger
end

function print_ledger(io::IO, ledger::ActiveLedger)
    for id in ledger.ordered_ids
        show(io, MIME"text/plain"(), ledger.tokens[id])
        println(io, "\n")
    end
end
print_ledger(ledger::ActiveLedger) = print_ledger(stdout, ledger)

# ------------------------------------------------------------------------------
# Three-Track Railroad (Valid{T}, Warning{T}, Violation)
# ------------------------------------------------------------------------------

struct Valid{T}
    value::T
    token_id::UInt64
end

struct Warning{T}
    value::T
    warnings::Vector{Symbol}
    message::String
    token_id::UInt64
end

struct Violation
    code::Symbol
    message::String
    signage::String
    token_id::UInt64
end

const CivicResult{T} = Union{Valid{T}, Warning{T}, Violation}

and_then(::Function, res::Violation) = res
and_then(f::Function, res::Valid)     = f(res.value, res.token_id)

function and_then(f::Function, res::Warning)
    next_res = f(res.value, res.token_id)
    if next_res isa Valid
        return Warning(next_res.value, copy(res.warnings), res.message, next_res.token_id)
    elseif next_res isa Warning
        merged_warnings = vcat(res.warnings, next_res.warnings)
        merged_msg = "$(res.message); $(next_res.message)"
        return Warning(next_res.value, merged_warnings, merged_msg, next_res.token_id)
    else
        return next_res
    end
end

combine_results(::Function, resA::Violation, ::CivicResult) = resA
combine_results(::Function, ::CivicResult, resB::Violation) = resB
combine_results(::Function, resA::Violation, ::Violation)   = resA

function combine_results(f::Function, resA::Union{Valid, Warning}, resB::Union{Valid, Warning})
    parents = UInt64[resA.token_id, resB.token_id]
    combined_res = f(resA.value, resB.value, parents)
    combined_res isa Violation && return combined_res

    prior_warnings = Symbol[]
    prior_msgs = String[]
    if resA isa Warning
        append!(prior_warnings, resA.warnings)
        push!(prior_msgs, resA.message)
    end
    if resB isa Warning
        append!(prior_warnings, resB.warnings)
        push!(prior_msgs, resB.message)
    end

    isempty(prior_warnings) && return combined_res

    if combined_res isa Valid
        return Warning(combined_res.value, prior_warnings, join(prior_msgs, "; "), combined_res.token_id)
    else
        all_warnings = vcat(prior_warnings, combined_res.warnings)
        all_msgs = join(vcat(prior_msgs, [combined_res.message]), "; ")
        return Warning(combined_res.value, all_warnings, all_msgs, combined_res.token_id)
    end
end

function combine_results(f::Function, r1::CivicResult, r2::CivicResult, r3::CivicResult, rest::CivicResult...)
    merged_pairs = combine_results((a, b, pids) -> Valid((a, b), pids[1]), r1, r2)
    merged_pairs isa Violation && return merged_pairs

    all_vals = Any[merged_pairs.value[1], merged_pairs.value[2]]
    all_pids = UInt64[r1.token_id, r2.token_id]
    acc_res::CivicResult = merged_pairs

    for r in (r3, rest...)
        r isa Violation && return r
        push!(all_vals, r.value)
        push!(all_pids, r.token_id)
        acc_res = combine_results((prev, cur, _) -> Valid(nothing, r.token_id), acc_res, r)
    end

    final_res = f(Tuple(all_vals), all_pids)
    final_res isa Violation && return final_res

    if acc_res isa Warning
        if final_res isa Valid
            return Warning(final_res.value, copy(acc_res.warnings), acc_res.message, final_res.token_id)
        else
            return Warning(final_res.value, vcat(acc_res.warnings, final_res.warnings),
                           "$(acc_res.message); $(final_res.message)", final_res.token_id)
        end
    end
    return final_res
end

# ------------------------------------------------------------------------------
# Pretty-Printers (Base.show)
# ------------------------------------------------------------------------------

function Base.show(io::IO, p::ProvenanceToken)
    print(io, "ProvenanceToken(#$(Int(p.id)) | $(p.status) | Step $(p.step) | $(p.source).$(p.operation))")
end

function Base.show(io::IO, ::MIME"text/plain", p::ProvenanceToken)
    parent_str = isempty(p.parents) ? "None" : join(Int.(p.parents), ", ")
    println(io, "ProvenanceToken #$(Int(p.id)) [$(p.status) | Step $(p.step)]")
    println(io, "  Scope:   $(p.epoch_id) @ $(Dates.format(p.timestamp, "yyyy-mm-ddTHH:MM:SSZ"))")
    println(io, "  Action:  $(p.source).$(p.operation) (parents: $(parent_str))")
    println(io, "  Signage: $(p.signage)")
    print(io,   "  Note:    $(p.note)")
end

Base.show(io::IO, led::ActiveLedger) =
    print(io, "ActiveLedger(:$(led.epoch_id), tokens=$(length(led.ordered_ids)))")
Base.show(io::IO, ::NullLedger) =
    print(io, "NullLedger()")

Base.show(io::IO, r::Valid) =
    print(io, "Valid($(r.value) | Token #$(Int(r.token_id)))")
Base.show(io::IO, r::Warning) =
    print(io, "Warning($(r.value), warnings=$(r.warnings) | \"$(r.message)\" | Token #$(Int(r.token_id)))")
Base.show(io::IO, v::Violation) =
    print(io, "Violation(:$(v.code), \"$(v.message)\" | Rule: $(v.signage) | Token #$(Int(v.token_id)))")
