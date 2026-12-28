# sandbox/hello_world.jl — Experimental playground (separate from src/)

println("Hello, Glass_Box!")

# 1. Basic functions & Unicode math identifiers (type \alpha + Tab in REPL)
α = 10
β = 32
add(x, y) = x + y
println("α + β = ", add(α, β))

# 2. Multiple dispatch in action (functions specialize on argument combinations)
struct Room end
struct Guest end

interact(a::Room, b::Guest) = "Assigning guest to room"
interact(a::Room, b::Room)  = "Merging adjacent rooms"
interact(a::Guest, b::Guest) = "Grouping party members"

println(interact(Room(), Guest()))
println(interact(Room(), Room()))

# 3. Inspecting types and memory layout
struct Tag{Name}
    id::UInt32
end

r = Tag{:Room}(101)
g = Tag{:Guest}(101)

println("r === g? ", r === g)                 # false — distinct types at compile time
println("isbitstype(Tag{:Room})? ", isbitstype(typeof(r)))
