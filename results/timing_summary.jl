# Summarize the files written by timing.jl in timings/: one line for each fit, with the
# medians over the seeds, in timings/summary.csv and in the table of timings/table.md.
# The files written by timing_dhmc.jl in timings/dhmc/ give timings/dhmc/summary.csv and the
# DHMC columns of that table, and those of timing_turing.jl in timings/turing/ the same for
# Turing. A fit has the same name in the three notebooks.
# The last five columns of the table in docs/src/results.md come from the files of
# compare_dhmc.jl in dhmc/ and of compare_turing.jl in turing/, and from the total times per
# chapter.
#
#   julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing_summary.jl

using CSV, DataFrames, Statistics, Printf

const DIR = joinpath(@__DIR__, "timings")
const PAGE = joinpath(DIR, "table.md")
const START, STOP = "\n## Results\n", "\n## Not timed\n"     # the table goes between these headings

read_all(suffix) = reduce(vcat,
    [CSV.read(joinpath(DIR, f), DataFrame; types = Dict(:chapter => String))
     for f in sort(readdir(DIR)) if endswith(f, suffix)])

runs, builds = read_all("_runs.csv"), read_all("_builds.csv")
runs.ess_per_s = runs.ess_bulk_min ./ runs.total_max_s
runs.us_per_leapfrog = 1e6 .* runs.sampling_sum_s ./ runs.leapfrog_steps

summary = combine(groupby(runs, [:chapter, :line, :fit, :model, :chains, :num_warmup, :num_samples, :delta, :n_parameters]),
    nrow => :runs,
    [:warmup_max_s, :sampling_max_s, :total_max_s, :wall_s, :ess_bulk_min, :ess_per_s] .=> median .=> identity,
    :ess_per_s => minimum => :ess_per_s_low, :ess_per_s => maximum => :ess_per_s_high,
    :us_per_leapfrog => median => :us_per_leapfrog,
    :rhat_max => maximum => :rhat_max, :divergent => maximum => :divergent_max,
    :max_treedepth => maximum => :max_treedepth_max)

# The build of the program a fit uses: the last one of that name above the fit
summary.build_s = map(eachrow(summary)) do r
    b = builds[(builds.chapter .== r.chapter) .& (builds.model .== r.model) .& (builds.line .<= r.line), :]
    isempty(b) ? missing : b.build_s[argmax(b.line)]
end
CSV.write(joinpath(DIR, "summary.csv"),
    transform(summary, names(summary, Float64) .=> ByRow(x -> round(x; sigdigits = 5)) .=> identity))

# --- the same for DynamicHMC and Turing, for the chapters that have been timed

# The medians of timings/<sampler>/, by chapter and name of the fit; also in summary.csv there
function read_sampler(sampler)
    dir = joinpath(DIR, sampler)
    files = isdir(dir) ? filter(endswith("_runs.csv"), sort(readdir(dir))) : String[]
    fits = Dict{Tuple{String,String},DataFrameRow}()
    isempty(files) && return fits
    druns = reduce(vcat, [CSV.read(joinpath(dir, f), DataFrame; types = Dict(:chapter => String)) for f in files])
    druns.ess_per_s = druns.ess_bulk_min ./ druns.total_max_s
    dsummary = combine(groupby(druns, [:chapter, :line, :fit, :model, :chains, :num_samples, :n_parameters, :compile_s]),
        nrow => :runs,
        [:total_max_s, :wall_s, :ess_bulk_min, :ess_per_s] .=> median .=> identity,
        :ess_per_s => minimum => :ess_per_s_low, :ess_per_s => maximum => :ess_per_s_high,
        :rhat_max => maximum => :rhat_max, :divergent => maximum => :divergent_max,
        :max_treedepth => maximum => :max_treedepth_max)
    CSV.write(joinpath(dir, "summary.csv"),
        transform(dsummary, names(dsummary, Float64) .=> ByRow(x -> round(x; sigdigits = 5)) .=> identity))
    for r in eachrow(dsummary)
        fits[(r.chapter, r.fit)] = r
    end
    unknown = setdiff(keys(fits), zip(summary.chapter, summary.fit))
    isempty(unknown) || @warn "fits without a Stan fit of the same name, not in the table" sampler unknown
    fits
end
dhmc, turing = read_sampler("dhmc"), read_sampler("turing")

number(x) = x >= 100 ? string(round(Int, x)) : string(round(x; sigdigits = 3))
function sampler_cells(fits, r)
    d = get(fits, (r.chapter, r.fit), nothing)
    d === nothing ? ["–", "–", "–"] :
        [number(d.total_max_s), string(round(Int, d.ess_bulk_min)), number(d.ess_per_s)]
end

io = IOBuffer()
println(io, "| Ch. | Fit | Build (s) | Warmup (s) | Sampling (s) | Min. ESS | ESS/s | ESS/s, range | R_hat | Divergent | DHMC (s) | DHMC min. ESS | DHMC ESS/s | Turing (s) | Turing min. ESS | Turing ESS/s |")
println(io, "|:--|:--|--:|--:|--:|--:|--:|:-:|--:|--:|--:|--:|--:|--:|--:|--:|")
for r in eachrow(summary)
    @printf(io, "| %s | `%s` | %.1f | %s | %s | %d | %s | %s – %s | %.3f | %d | %s |\n", parse(Int, r.chapter), r.fit,
        r.build_s, number(r.warmup_max_s), number(r.sampling_max_s), round(Int, r.ess_bulk_min), number(r.ess_per_s),
        number(r.ess_per_s_low), number(r.ess_per_s_high), r.rhat_max, r.divergent_max,
        join([sampler_cells(dhmc, r); sampler_cells(turing, r)], " | "))
end
text = read(PAGE, String)
a, b = findfirst(START, text), findfirst(STOP, text)
write(PAGE, text[1:last(a)] * "\n" * String(take!(io)) * text[first(b):end])

# --- the table per chapter: keep its first three columns and write the others

const RESULTS = joinpath(@__DIR__, "..", "docs", "src", "results.md")

# The number of models compared, and the largest |z| of their parameters
function compared_cell(sampler, chapter)
    folder = joinpath(@__DIR__, sampler)
    files = filter(f -> endswith(f, "_cmp.csv") && (chapter == "all" || startswith(f, chapter)), readdir(folder))
    isempty(files) && return "–"
    tables = [CSV.read(joinpath(folder, f), DataFrame) for f in files]
    n = sum(length(unique(c.model)) for c in tables)
    chapter == "all" && return string(n)
    @sprintf("%d, %.2f", n, maximum(maximum(filter(isfinite, abs.(c.z))) for c in tables))
end

# The total time of the DHMC, the Turing and the Stan fits, each the median of its slowest chain.
# All three are over the fits that DHMC has a time for
function time_cells(chapter)
    s = summary[(chapter .== "all") .| (summary.chapter .== chapter), :]
    nrow(s) == 0 && return ["–", "–", "–"]
    d = [get(dhmc, (r.chapter, r.fit), nothing) for r in eachrow(s)]
    timed = d .!== nothing
    all(timed) || @warn "fits without a DHMC time, left out of the totals" chapter fits = s.fit[.!timed]
    any(timed) || return ["–", "–", number(sum(s.total_max_s))]
    [number(sum(r.total_max_s for r in d[timed])), turing_time(s[timed, :], chapter), number(sum(s.total_max_s[timed]))]
end

# A dash as long as one of the fits has no Turing time: a total of part of them can't be compared
function turing_time(s, chapter)
    t = [get(turing, (r.chapter, r.fit), nothing) for r in eachrow(s)]
    missing_fits = s.fit[t .=== nothing]
    isempty(missing_fits) && return number(sum(r.total_max_s for r in t))
    chapter != "all" && length(missing_fits) < nrow(s) &&
        @warn "fits without a Turing time, so no total for the chapter" chapter fits = missing_fits
    "–"
end

rows = map(readlines(RESULTS)) do line
    startswith(line, "|") || return line
    cells = strip.(split(line, r"(?<!\\)\|")[2:4])     # not at an escaped bar
    m = match(r"^(\d+)\. ", cells[1])
    chapter = m === nothing ? "all" : lpad(m[1], 2, '0')
    new = startswith(cells[1], "Chapter") ?
        ["DHMC vs Stan: models, max \\|z\\|", "Turing vs Stan: models, max \\|z\\|", "DHMC (s)", "Turing (s)", "Stan (s)"] :
        startswith(cells[1], ":-") ? [":-:", ":-:", "--:", "--:", "--:"] :
        [compared_cell("dhmc", chapter); compared_cell("turing", chapter); time_cells(chapter)]
    replace("| " * join([cells; new], " | ") * " |", "|  |" => "| |")
end
write(RESULTS, join(rows, "\n") * "\n")
@printf("%d fits, %d programs built, %d runs; %d DHMC fits, %d Turing fits\n",
    nrow(summary), nrow(builds), nrow(runs), length(dhmc), length(turing))
