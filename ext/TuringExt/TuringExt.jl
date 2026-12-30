# Sampling with Turing.jl, loaded with `using Turing, MCMCChains`.

module TuringExt

using ARMModeling
using ARMModeling: flat_names, flat_values, summary_df
import ARMModeling: posterior_df, loglik, turing_sample, draws_array, turing_summary,
    sampler_summary, turing_elapsed
using Turing
using Turing: DynamicPPL
using MCMCChains: Chains
import LogDensityProblems
import ReverseDiff

include("tape.jl")
include("sampling.jl")
include("results.jl")

end # module
