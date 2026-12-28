# ==============================================================================
# Glass_Box — Symbolic Domain Kernel
# Top-Level Module Entry Point
# ==============================================================================

module GlassBox

# Phase 1: Subgrade (Bottom-up dependency order)
include("subgrade/Provenance.jl")
include("subgrade/CivicSet.jl")
include("subgrade/CivicFiber.jl")
include("subgrade/FOL.jl")

end # module GlassBox
