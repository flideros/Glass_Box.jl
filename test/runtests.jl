# ==============================================================================
# Glass_Box — Master Test Suite Entry Point
# ==============================================================================

using Test
using Dates
using JSON

include(joinpath(@__DIR__, "..", "src", "GlassBox.jl"))
using .GlassBox

@testset "Glass_Box Symbolic Domain Kernel" begin
    include("subgrade_tests.jl")
end
