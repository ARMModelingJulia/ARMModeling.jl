# Time the DynamicHMC models of the notebooks (see timings/README.md). Run it for one chapter,
# with a thread for each chain:
#
#   julia -t 4 --project=$HOME/.julia/dev/ARMDHMCPluto timing_dhmc.jl 03
#
# The script runs the notebook of the active project, with its own `dhmc_sample` in place of
# that of ARMDHMCPlutoSupport.jl. The four chains run at the same time, as those of CmdStan do
# in timing.jl. The first run of a model compiles its Julia code; it is timed separately. Every
# run is then repeated with other seeds, and a line is written for each. The notebook file
# itself is only read.
#
# The files go to timings/dhmc/, or to the folder in the environment variable ARM_TIMINGS.

# In a module, so that the names do not clash with those of the notebook
module TimingDHMC

using Dates, Printf, Random, Statistics
using ARMDHMCPlutoSupport
import ARMDHMCPlutoSupport as Support

const CHAPTER = ARGS[1]
const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "ARM")
const NOTEBOOK = joinpath(FOLDER,
    only(filter(f -> startswith(f, CHAPTER * "-") && endswith(f, ".jl"), readdir(FOLDER))))
const SOURCE = readlines(NOTEBOOK)
const OUT = get(ENV, "ARM_TIMINGS", joinpath(@__DIR__, "timings", "dhmc"))
const SHORT_RUN = 2.0             # seconds; shorter runs are repeated more often
const REPEATS = (short = 5, long = 3)

const RUNS = NamedTuple[]
const COMPILED = Dict{Any,Float64}()       # model type => seconds
const LABELS = Dict{String,Int}()

# The line of the notebook cell that (indirectly) made the call
function notebook_line()
    frames = filter(f -> string(f.file) == NOTEBOOK, stacktrace())
    isempty(frames) ? 0 : Int(last(frames).line)
end

# "fit_hs" for a line `fit_hs = dhmc_sample(...)`; otherwise the name of the model
function label(line, model)
    m = line == 0 ? nothing : match(r"^\s*(?:global\s+)?(\w+)\s*=[^=]", SOURCE[line])
    name = m === nothing ? model : String(m[1])
    k = LABELS[name] = get(LABELS, name, 0) + 1
    k == 1 ? name : "$(name)_$k"
end

# Four chains at the same time, joined into one result
function sample(model, t, seed; nchains, init = nothing, kwargs...)
    tasks = map(1:nchains) do c
        start = init isa AbstractVector ? init[c] : init       # a vector has a value for each chain
        Threads.@spawn Support.dhmc_sample(model, t; nchains = 1, rng = Xoshiro(100seed + c), init = start, kwargs...)
    end
    rs = fetch.(tasks)
    DHMCResult(t, first(rs).names, reduce(vcat, [r.chains for r in rs]), reduce(vcat, [r.elapsed for r in rs]))
end

function dhmc_sample(model, t; nchains = 4, rng = nothing, kwargs...)
    Threads.nthreads() >= nchains || error("start Julia with -t $nchains")
    line = notebook_line()
    name = string(nameof(typeof(model)))
    fit_name = label(line, name)
    compile_s = get!(COMPILED, (typeof(model), typeof(t))) do
        # One chain in one task, so that the compilation is not counted more than once
        (@timed sample(model, t, 0; nchains = 1, kwargs..., ndraws = 10)).compile_time
    end
    sample(model, t, 0; nchains, kwargs..., ndraws = 10)
    local fit
    k, n = 0, REPEATS.short
    while k < n
        k += 1
        load = Sys.loadavg()[1]
        GC.gc()
        wall = @elapsed fit = sample(model, t, k; nchains, kwargs...)
        k == 1 && wall > SHORT_RUN && (n = REPEATS.long)
        push!(RUNS, measure(fit, line, fit_name, name, k, wall, compile_s, load))
        r = last(RUNS)
        @printf("%-28s seed %d  wall %8.2f s  chains %8.2f s  min ESS %6.0f  R_hat %.3f  divergent %d\n",
            fit_name, k, wall, r.total_max_s, r.ess_bulk_min, r.rhat_max, r.divergent)
        flush(stdout)
    end
    fit
end

function measure(fit, line, fit_name, model, seed, wall, compile_s, load)
    s = dhmc_summary(fit)
    ess = filter(row -> isfinite(row.ess), s)     # constants have no ESS
    trees = reduce(vcat, [ch.tree_statistics for ch in fit.chains])
    summary = tree_summary(fit)
    (; chapter = CHAPTER, line, fit = fit_name, model, seed,
        chains = length(fit.chains),
        num_samples = size(first(fit.chains).posterior_matrix, 2),
        n_parameters = nrow(ess),
        compile_s = round(compile_s; digits = 2),
        wall_s = round(wall; digits = 3),
        total_max_s = round(maximum(fit.elapsed); digits = 3),
        total_sum_s = round(sum(fit.elapsed); digits = 3),
        ess_bulk_min = round(minimum(ess.ess); digits = 1),
        ess_bulk_median = round(median(ess.ess); digits = 1),
        slowest_parameter = ess.parameters[argmin(ess.ess)],
        rhat_max = round(maximum(filter(isfinite, ess.rhat)); digits = 5),
        divergent = summary.termination_counts.divergence,
        max_treedepth = summary.termination_counts.max_depth,
        leapfrog_steps = sum(x -> x.steps, trees),
        load_before = round(load; digits = 2))
end

# The notebooks activate ~/.julia/dev/ARMDHMCPluto; keep the project given by --project
is_activate(ex) = ex isa Expr && ex.head === :call && ex.args[1] == :(Pkg.activate)
strip_activate(ex) = is_activate(ex) ? nothing :
    ex isa Expr ? Expr(ex.head, map(strip_activate, ex.args)...) : ex

function save()
    mkpath(OUT)
    isempty(RUNS) || CSV.write(joinpath(OUT, "$(CHAPTER)_runs.csv"), DataFrame(RUNS))
    println("===== done: $(length(COMPILED)) models, $(length(RUNS)) runs  ", now())
end

end # module

using REPL

# The notebook finds this before the one exported by ARMDHMCPlutoSupport.jl
const dhmc_sample = TimingDHMC.dhmc_sample

println("===== ", basename(TimingDHMC.NOTEBOOK), "  ", TimingDHMC.now())
include(ex -> REPL.softscope(TimingDHMC.strip_activate(ex)), TimingDHMC.NOTEBOOK)
TimingDHMC.save()
