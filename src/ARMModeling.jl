"""
    ARMModeling

The datasets and the functions shared by the notebook projects for Gelman and Hill's
*Data Analysis Using Regression and Multilevel/Hierarchical Models* (ARM), starting with
ARMCmdStanPluto. Projects for DynamicHMC and Turing are planned.

Each project loads its support package (ARMCmdStanPlutoSupport for CmdStan), which
re-exports this package and adds the code for its sampler.

It holds the ARM datasets (`arm_datadir`) and the functions the notebooks share
(`posterior_df`, `model_summary`, `link`, `lppd`, `psisloo`, …). The methods for
CmdStan.jl results and the plotting functions live in package extensions and become
available once CmdStan or Makie/CairoMakie is loaded.
"""
module ARMModeling

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using KernelDensity, LaTeXStrings

using PSIS: PSIS
using StatsFuns: logistic, logsumexp, log1pexp, softmax, logaddexp, log1mexp
using SpecialFunctions: loggamma, logabsbinomial
using CategoricalArrays: CategoricalArrays
using DocStringExtensions: SIGNATURES

"""
Default figure size used by the plotting functions and the notebooks.
"""
default_figure_resolution = (1100, 600)

"""
    arm_datadir(parts...)

Path to an ARM dataset shipped with this package; `data/README.md` lists them.

### Example
```julia
radon = CSV.read(arm_datadir("radon", "radon.csv"), DataFrame)
```
"""
arm_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", parts...))

"""
    jitter(x, j = 0.5)

`x` plus a random draw from `Uniform(-j, j)`, to spread overlapping points in a
plot.
"""
jitter(x, j = 0.5) = x + rand(Uniform(-j, j))

# Generic functions the support packages and the CmdStan extension add methods to
include("interface.jl")

include("general/link.jl")
include("general/model_summary.jl")
include("general/summary_value.jl")
include("general/scale.jl")
include("general/compare_posteriors.jl")
include("general/compare_estimates.jl")
include("general/radon.jl")
include("general/layout.jl")

# Log probabilities and model comparison
include("loo/lpmf.jl")
include("loo/lppd.jl")
include("loo/psis.jl")
include("loo/loglik.jl")

include("plotting/ellipse.jl")
include("plotting/binary.jl")
# Internal utilities for the plotting extension
include("plotting/bin_vector.jl")
include("plotting/rank_vector.jl")
# Function stubs filled in by the Makie extension
include("plotting/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(cmdstan_error_hint, MethodError)
end

export
    arm_datadir,
    jitter,
    jitter_binary,
    binned_residuals,
    default_figure_resolution,
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    summary_value,
    notebook_layout,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf

end # module
