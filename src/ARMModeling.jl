"""
    ARMModeling

The datasets and the functions shared by the notebook projects for Gelman and Hill's
*Data Analysis Using Regression and Multilevel/Hierarchical Models* (ARM): ARMCmdStanPluto,
ARMDHMCPluto and ARMTuringPluto.

It holds the ARM datasets (`arm_datadir`) and the functions that only these notebooks use
(`compare_estimates`, `minnesota_radon`, `binned_residuals`, …). It also exports the functions
of StatBookSuiteTools.jl, which the notebooks share with those of other books (`posterior_df`,
`model_summary`, `link`, `lppd`, `psisloo`, …). The code for each sampler and the plotting
functions load with these packages:

* `using CmdStan`: `posterior_df`, `fit_summary`, `distr` and `loglik` for CmdStan.jl results,
  `compare_with_stan`, `cmdstan_info`;
* `using DynamicHMC`: `dhmc_sample` and the functions for its results;
* `using Turing, MCMCChains`: `turing_sample` and the functions for its results;
* `using Makie` or `using CairoMakie`: `trankplot`, `plot_chains`.
"""
module ARMModeling

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using KernelDensity, LaTeXStrings

# The functions that the notebooks of several book suites share
using StatBookSuiteTools

"""
    arm_datadir(parts...)

Path to an ARM dataset shipped with this package; `data/README.md` lists them.

### Example
```julia
radon = CSV.read(arm_datadir("radon", "radon.csv"), DataFrame)
```
"""
arm_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", parts...))

include("compare_estimates.jl")
include("radon.jl")
include("binary.jl")

# The functions of StatBookSuiteTools.jl that the notebooks use
export
    # draws and summaries
    posterior_df,
    fit_summary,
    distr,
    model_summary,
    summary_value,
    compare_posteriors,
    link,
    scale_df_cols!,
    jitter,
    # samplers
    compare_with_stan,
    cmdstan_info,
    DHMCResult,
    dhmc_sample,
    draws_array,
    dhmc_summary,
    tree_summary,
    dhmc_elapsed,
    OrderedVector,
    as_interval,
    turing_sample,
    turing_summary,
    sampler_summary,
    turing_elapsed,
    # log probabilities and model comparison
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf,
    loglik,
    lppd,
    psisloo,
    pk_qualify,
    waic,
    var2,
    # plots and notebooks
    trankplot,
    plot_chains,
    getellipsepoints,
    notebook_layout,
    default_figure_resolution

export
    arm_datadir,
    jitter_binary,
    binned_residuals

end # module
