# Time the Stan models of the notebooks (see timings/README.md). Run it for one chapter:
#
#   julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing.jl 03
#
# The script runs the notebook of the active project, with its own `StanModel` and `stan`
# in place of those of CmdStan.jl. `StanModel` always builds the executable, and times it.
# `stan` repeats every `Sample` run with the seeds 1, 2, ... and writes a line for each run.
# The notebook file itself is only read.
#
# The files go to timings/, or to the folder in the environment variable ARM_TIMINGS.

# In a module, so that the names do not clash with those of the notebook
module Timing

using Printf, Dates, Statistics
using CSV, DataFrames
import CmdStan

const CHAPTER = ARGS[1]
const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "ARM")
const NOTEBOOK = joinpath(FOLDER,
    only(filter(f -> startswith(f, CHAPTER * "-") && endswith(f, ".jl"), readdir(FOLDER))))
const SOURCE = readlines(NOTEBOOK)
const OUT = get(ENV, "ARM_TIMINGS", joinpath(@__DIR__, "timings"))
const SHORT_RUN = 2.0             # seconds; shorter runs are repeated more often
const REPEATS = (short = 5, long = 3)

const RUNS = NamedTuple[]
const BUILDS = NamedTuple[]
const LABELS = Dict{String,Int}()

# The line of the notebook cell that (indirectly) made the call
function notebook_line()
    frames = filter(f -> string(f.file) == NOTEBOOK, stacktrace())
    isempty(frames) ? 0 : Int(last(frames).line)
end

# "fit_hs" for a line `fit_hs = stan(...)`; otherwise the name of the model
function label(line, model)
    m = line == 0 ? nothing : match(r"^\s*(?:global\s+)?(\w+)\s*=[^=]", SOURCE[line])
    name = m === nothing ? model : String(m[1])
    k = LABELS[name] = get(LABELS, name, 0) + 1
    k == 1 ? name : "$(name)_$k"
end

function StanModel(name, source; kwargs...)
    seconds = @elapsed m = CmdStan.StanModel(name, source; cache = false, kwargs...)
    push!(BUILDS, (; chapter = CHAPTER, model = name, line = notebook_line(),
        build_s = round(seconds; digits = 2)))
    @printf("%-28s build %.1f s\n", name, seconds)
    m
end

# Methods without chains, such as Optimize, are not timed
stan(model, method; kwargs...) = CmdStan.stan(model, method; kwargs...)

function stan(model, method::CmdStan.Sample; kwargs...)
    line = notebook_line()
    fit_name = label(line, model.name)
    local fit
    k, n = 0, REPEATS.short
    while k < n
        k += 1
        load = Sys.loadavg()[1]
        wall = @elapsed fit = CmdStan.stan(model, method; kwargs..., seed = k)
        k == 1 && wall > SHORT_RUN && (n = REPEATS.long)
        push!(RUNS, measure(fit, line, fit_name, k, wall, load))
        r = last(RUNS)
        @printf("%-28s seed %d  wall %8.2f s  chains %8.2f s  min ESS %6.0f  R_hat %.3f  divergent %d\n",
            fit_name, k, wall, r.total_max_s, r.ess_bulk_min, r.rhat_max, r.divergent)
        flush(stdout)
    end
    fit
end

function measure(fit, line, fit_name, seed, wall, load)
    csvs = CmdStan.stan_csvs(fit)
    t = [c.timing for c in csvs]
    warmup = [x["Warm-up"] for x in t]
    sampling = [x["Sampling"] for x in t]
    s = DataFrame(CmdStan.stan_summary(fit))
    # Only the variables of the `parameters` block, which every sampler has
    pars = CmdStan.parameter_names(fit.model)
    s = s[[any(p -> n == p || startswith(n, p * "["), pars) for n in s.name], :]
    ess = filter(row -> isfinite(row.ESS_bulk), s)     # constants have no ESS
    hmc = CmdStan.method_variables(fit)
    depth = something(fit.method.max_depth, 10)
    (; chapter = CHAPTER, line, fit = fit_name, model = fit.model.name, seed,
        chains = length(csvs),
        num_warmup = something(fit.method.num_warmup, 1000),
        num_samples = something(fit.method.num_samples, 1000),
        delta = something(fit.method.delta, 0.8),
        n_parameters = nrow(ess),
        wall_s = round(wall; digits = 3),
        warmup_max_s = maximum(warmup),
        sampling_max_s = maximum(sampling),
        sampling_sum_s = round(sum(sampling); digits = 3),
        total_max_s = round(maximum(warmup .+ sampling); digits = 3),
        total_sum_s = round(sum(warmup) + sum(sampling); digits = 3),
        ess_bulk_min = minimum(ess.ESS_bulk),
        ess_bulk_median = median(ess.ESS_bulk),
        ess_tail_min = minimum(filter(isfinite, ess.ESS_tail)),
        slowest_parameter = ess.name[argmin(ess.ESS_bulk)],
        rhat_max = maximum(filter(isfinite, ess.R_hat)),
        divergent = Int(sum(hmc.divergent__)),
        max_treedepth = count(>=(depth), hmc.treedepth__),
        leapfrog_steps = Int(sum(hmc.n_leapfrog__)),
        load_before = round(load; digits = 2))
end

# The notebooks activate ~/.julia/dev/ARMCmdStanPluto; keep the project given by --project
is_activate(ex) = ex isa Expr && ex.head === :call && ex.args[1] == :(Pkg.activate)
strip_activate(ex) = is_activate(ex) ? nothing :
    ex isa Expr ? Expr(ex.head, map(strip_activate, ex.args)...) : ex

function save()
    mkpath(OUT)
    isempty(BUILDS) || CSV.write(joinpath(OUT, "$(CHAPTER)_builds.csv"), DataFrame(BUILDS))
    isempty(RUNS) || CSV.write(joinpath(OUT, "$(CHAPTER)_runs.csv"), DataFrame(RUNS))
    println("===== done: $(length(BUILDS)) builds, $(length(RUNS)) runs  ", now())
end

end # module

using REPL

# The notebook finds these before the ones exported by CmdStan.jl
const StanModel = Timing.StanModel
const stan = Timing.stan

# Build a small model first, so that the first build of the notebook is like the others
Timing.CmdStan.StanModel("first_build", "parameters { real x; } model { x ~ std_normal(); }"; cache = false)

println("===== ", basename(Timing.NOTEBOOK), "  ", Timing.now())
include(ex -> REPL.softscope(Timing.strip_activate(ex)), Timing.NOTEBOOK)
Timing.save()
