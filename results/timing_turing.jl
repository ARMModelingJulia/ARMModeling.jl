# Time the Turing.jl models of the notebooks (see timings/README.md). Run it for one chapter,
# with a thread for each chain:
#
#   julia -t 4 --project=$HOME/.julia/dev/ARMTuringPluto timing_turing.jl 03
#
# The script runs the notebook of the active project, with its own `turing_sample` in place of
# that of ARMTuringPlutoSupport. The four chains run at the same time, as those of CmdStan do
# in timing.jl; in the notebooks they run one after another. The first run of a model compiles
# its Julia code; it is timed separately. Every run is then repeated with other seeds, and a
# line is written for each. The notebook file itself is only read.
#
# The files go to timings/turing/, or to the folder in the environment variable ARM_TIMINGS.

# In a module, so that the names do not clash with those of the notebook
module TimingTuring

using Dates, Printf, Random, Statistics
using ARMTuringPlutoSupport
import ARMTuringPlutoSupport as Support

const CHAPTER = ARGS[1]
const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "ARM")
const NOTEBOOK = joinpath(FOLDER,
    only(filter(f -> startswith(f, CHAPTER * "-") && endswith(f, ".jl"), readdir(FOLDER))))
const SOURCE = readlines(NOTEBOOK)
const OUT = get(ENV, "ARM_TIMINGS", joinpath(@__DIR__, "timings", "turing"))
const SHORT_RUN = 2.0             # seconds; shorter runs are repeated more often
const REPEATS = (short = 5, long = 3)

const RUNS = NamedTuple[]
const COMPILED = Dict{Any,Float64}()       # types of the model and the sampler => seconds
const LABELS = Dict{String,Int}()

# The line of the notebook cell that (indirectly) made the call
function notebook_line()
    frames = filter(f -> string(f.file) == NOTEBOOK, stacktrace())
    isempty(frames) ? 0 : Int(last(frames).line)
end

# "fit_hs" for a line `fit_hs = turing_sample(...)`; otherwise the name of the model
function label(line, model)
    m = line == 0 ? nothing : match(r"^\s*(?:global\s+)?(\w+)\s*=[^=]", SOURCE[line])
    name = m === nothing ? model : String(m[1])
    k = LABELS[name] = get(LABELS, name, 0) + 1
    k == 1 ? name : "$(name)_$k"
end

# The chains run at the same time. Turing.jl gives each its own copy of the model and records
# its own ReverseDiff tape.
sample(model, seed; kwargs...) =
    Support.turing_sample(model; kwargs..., rng = Xoshiro(100seed), ensemble = MCMCThreads())

# The time of each chain, warmup included
function chain_seconds(fit)
    s = vec(collect(Float64, fit.info.stop_time .- fit.info.start_time))
    length(s) == size(fit, 3) || error("no time for each chain")
    s
end

# The same sampler with a short warmup, for the runs that only compile the code
short_warmup(s::NUTS{AD,M}) where {AD,M} =
    NUTS(min(s.n_adapts, 20), s.δ, s.max_depth, s.Δ_max, s.ϵ, M; adtype = s.adtype)

function turing_sample(model; sampler = NUTS(1000, 0.8), nchains = 4, rng = nothing, ensemble = nothing, kwargs...)
    Threads.nthreads() >= nchains || error("start Julia with -t $nchains")
    line = notebook_line()
    name = string(nameof(model))
    fit_name = label(line, name)
    quick = (; kwargs..., sampler = short_warmup(sampler), ndraws = 10)
    haskey(quick, :discard_adapt) && (quick = Base.structdiff(quick, NamedTuple{(:discard_adapt,)}))
    compile_s = get!(COMPILED, (typeof(model), typeof(sampler))) do
        # One chain, so that the compilation is not counted more than once. Starting values
        # for each chain are those of the first
        one = get(quick, :init, nothing) isa AbstractVector ? (; quick..., init = first(quick.init)) : quick
        (@timed Support.turing_sample(model; one..., nchains = 1, rng = Xoshiro(0))).compile_time
    end
    sample(model, 0; quick..., nchains)
    local fit
    k, n = 0, REPEATS.short
    while k < n
        k += 1
        load = Sys.loadavg()[1]
        GC.gc()
        wall = @elapsed fit = sample(model, k; kwargs..., sampler, nchains)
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
    s = turing_summary(fit)
    # Constants, such as the first element of a Cholesky factor, have no ESS
    ess = filter(row -> isfinite(row.ess) && row.std > 1e-12, s)
    seconds = chain_seconds(fit)
    # Missing for the starting point, which is in the result with `discard_adapt = false`
    internal(name) = skipmissing(vec(fit[name].data))
    (; chapter = CHAPTER, line, fit = fit_name, model, seed,
        chains = size(fit, 3),
        num_samples = size(fit, 1),
        n_parameters = nrow(ess),
        compile_s = round(compile_s; digits = 2),
        wall_s = round(wall; digits = 3),
        total_max_s = round(maximum(seconds); digits = 3),
        total_sum_s = round(sum(seconds); digits = 3),
        ess_bulk_min = round(minimum(ess.ess); digits = 1),
        ess_bulk_median = round(median(ess.ess); digits = 1),
        slowest_parameter = ess.parameters[argmin(ess.ess)],
        rhat_max = round(maximum(filter(isfinite, ess.rhat)); digits = 5),
        divergent = Int(sum(internal(:numerical_error))),
        max_treedepth = count(>=(10), internal(:tree_depth)),
        leapfrog_steps = Int(sum(internal(:n_steps))),
        load_before = round(load; digits = 2))
end

# The notebooks activate ~/.julia/dev/ARMTuringPluto; keep the project given by --project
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

# The notebook finds this before the one exported by ARMTuringPlutoSupport
const turing_sample = TimingTuring.turing_sample

println("===== ", basename(TimingTuring.NOTEBOOK), "  ", TimingTuring.now())
include(ex -> REPL.softscope(TimingTuring.strip_activate(ex)), TimingTuring.NOTEBOOK)
TimingTuring.save()
