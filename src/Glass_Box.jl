# ==============================================================================
# Glass_Box — Symbolic Domain Kernel
# Top-Level Module Entry Point
# ==============================================================================

module Glass_Box

# Phase 1: Subgrade (Bottom-up dependency order)
include("subgrade/Provenance.jl")
include("subgrade/CivicSet.jl")
include("subgrade/CivicFiber.jl")
include("subgrade/FOL.jl")

# Phase 2: Structural Fill
include("fill/Interval.jl")
include("fill/Bags.jl")

end # module Glass_Box
