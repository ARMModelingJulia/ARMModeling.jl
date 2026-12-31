# Functions

The datasets and functions of ARMModeling.jl. Most functions come from [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl) and are exported here. The functions for a sampler load with its package; see [Using a sampler](@ref).

```@docs
ARMModeling
```

## Datasets

```@docs
arm_datadir
```

## Posteriors and summaries

`posterior_df`, `fit_summary`, `distr` and `loglik` need the package of the sampler.

```@docs
posterior_df
fit_summary
distr
model_summary
summary_value
compare_posteriors
compare_estimates
minnesota_radon
link
scale_df_cols!
jitter
```

## CmdStan.jl

These need `using CmdStan`.

```@docs
compare_with_stan
cmdstan_info
```

## DynamicHMC.jl

These need `using DynamicHMC`.

```@docs
dhmc_sample
DHMCResult
dhmc_summary
draws_array
tree_summary
dhmc_elapsed
OrderedVector
as_interval
```

## Turing.jl

These need `using Turing, MCMCChains`. [`draws_array`](@ref) also works on `Chains`.

```@docs
turing_sample
turing_summary
sampler_summary
turing_elapsed
```

## Log probabilities and model comparison

```@docs
binomial_logit_lpmf
poisson_log_lpmf
categorical_logit_lpmf
neg_binomial_2_log_lpmf
ordered_logistic_lpmf
loglik
lppd
psisloo
pk_qualify
waic
var2
```

## Plotting and notebooks

`trankplot` and `plot_chains` need `using Makie` or `using CairoMakie`.

```@docs
trankplot
plot_chains
jitter_binary
binned_residuals
getellipsepoints
notebook_layout
default_figure_resolution
```
