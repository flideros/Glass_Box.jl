# ==============================================================================
# Glass_Box — Master Test Suite Entry Point
# ==============================================================================

using Test
using Dates
using JSON

include(joinpath(@__DIR__, "..", "src", "Glass_Box.jl"))
using .Glass_Box

@testset "Glass_Box Symbolic Domain Kernel" begin
    include("subgrade_tests.jl")
    include("fill_tests.jl")
end
