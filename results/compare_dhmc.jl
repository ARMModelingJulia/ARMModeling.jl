# Run a notebook of ARMDHMCPluto.jl with its comparison with Stan, and write the comparison to
# dhmc/<chapter>_cmp.csv: a line for each parameter that is compared.
#
#   julia --project=$HOME/.julia/dev/ARMDHMCPluto compare_dhmc.jl 03
#
# It needs CmdStan.jl in the default environment, and a CmdStan installation.

ENV["ARM_STAN"] = "true"

using ARMModeling, DynamicHMC, TransformVariables, REPL      # CSV.jl and DataFrames.jl come with the first

const CHAPTER = ARGS[1]
const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "ARM")
const NOTEBOOK = joinpath(FOLDER, only(filter(startswith(CHAPTER * "-"), readdir(FOLDER))))
const OUT = joinpath(@__DIR__, "dhmc")

# The notebooks activate ~/.julia/dev/ARMDHMCPluto; keep the project given by --project
is_activate(ex) = ex isa Expr && ex.head === :call && ex.args[1] == :(Pkg.activate)
strip_activate(ex) = is_activate(ex) ? nothing :
    ex isa Expr ? Expr(ex.head, map(strip_activate, ex.args)...) : ex

# The scope that Pluto uses for cells
include(ex -> REPL.softscope(strip_activate(ex)), NOTEBOOK)

mkpath(OUT)
let comparison = reduce(vcat, [r.comparison for r in stan_results])
    for c in names(comparison, Float64)
        comparison[!, c] = round.(comparison[!, c]; sigdigits = 5)
    end
    CSV.write(joinpath(OUT, "$(CHAPTER)_cmp.csv"), comparison)
    z = filter(isfinite, abs.(comparison.z))
    println("$CHAPTER: $(length(stan_results)) models, $(nrow(comparison)) parameters, max |z| $(round(maximum(z); digits = 2))")
end
