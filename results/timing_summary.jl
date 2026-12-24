# Summarize the files written by timing.jl in timings/: one line for each fit, with the
# medians over the seeds, in timings/summary.csv and in the table of docs/src/timings.md.
#
#   julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing_summary.jl

using CSV, DataFrames, Statistics, Printf

const DIR = joinpath(@__DIR__, "timings")
const PAGE = joinpath(@__DIR__, "..", "docs", "src", "timings.md")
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

number(x) = x >= 100 ? string(round(Int, x)) : string(round(x; sigdigits = 3))
io = IOBuffer()
println(io, "| Ch. | Fit | Build (s) | Warmup (s) | Sampling (s) | Min. ESS | ESS/s | ESS/s, range | R_hat | Divergent |")
println(io, "|:--|:--|--:|--:|--:|--:|--:|:-:|--:|--:|")
for r in eachrow(summary)
    @printf(io, "| %s | `%s` | %.1f | %s | %s | %d | %s | %s – %s | %.3f | %d |\n", parse(Int, r.chapter), r.fit,
        r.build_s, number(r.warmup_max_s), number(r.sampling_max_s), round(Int, r.ess_bulk_min), number(r.ess_per_s),
        number(r.ess_per_s_low), number(r.ess_per_s_high), r.rhat_max, r.divergent_max)
end
text = read(PAGE, String)
a, b = findfirst(START, text), findfirst(STOP, text)
write(PAGE, text[1:last(a)] * "\n" * String(take!(io)) * text[first(b):end])
@printf("%d fits, %d programs built, %d runs\n", nrow(summary), nrow(builds), nrow(runs))
