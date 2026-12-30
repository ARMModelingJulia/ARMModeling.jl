# Sampling with DynamicHMC.jl, loaded with `using DynamicHMC`.

module DynamicHMCExt

using ARMModeling
using ARMModeling: flat_names, flat_values, summary_df
import ARMModeling: posterior_df, loglik, dhmc_sample, draws_array, dhmc_summary, tree_summary,
    OrderedVector, as_interval
using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities
using LogDensityProblemsAD: ADgradient
import ForwardDiff
import ReverseDiff

include("sampling.jl")
include("results.jl")
include("transformations.jl")

end # module
