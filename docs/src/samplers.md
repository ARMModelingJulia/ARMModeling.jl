# Using a sampler

ARMModeling.jl works with three samplers. The code for each is a [package extension](https://pkgdocs.julialang.org/v1/creating-packages/#Conditional-loading-of-code-in-packages-(Extensions)): it loads when you load the packages of that sampler next to ARMModeling.jl. The extensions are in [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl), which ARMModeling.jl loads.

| Sampler | Load with | Adds |
|:--|:--|:--|
| CmdStan.jl | `using ARMModeling, CmdStan` | `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results, `compare_with_stan`, `cmdstan_info` |
| DynamicHMC.jl | `using ARMModeling, DynamicHMC, TransformVariables` | `dhmc_sample`, `posterior_df` and `loglik` of its results, `dhmc_summary`, `tree_summary`, `OrderedVector`, `as_interval` |
| Turing.jl | `using ARMModeling, Turing, MCMCChains` | `turing_sample`, `posterior_df` and `loglik` of its results, `turing_summary`, `sampler_summary` |

The packages of the sampler must be in your environment, for example after `Pkg.add(["ARMModeling", "Turing", "MCMCChains"])`. TransformVariables.jl has the transformations (`as`, `asℝ`, `asℝ₊`) that a DynamicHMC model needs.

The examples below fit the regression of a child's test score on the mother's IQ score, from section 3.1.

## CmdStan.jl

```julia
using ARMModeling, CmdStan

kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)

model = StanModel("kidiq", "
    data { int N; vector[N] x; vector[N] y; }
    parameters { real a; real b; real<lower=0> sigma; }
    model { y ~ normal(a + b * x, sigma); }")

fit = stan(model, Sample(); data = (N = nrow(kidiq), x = kidiq.mom_iq, y = kidiq.kid_score))
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```

## DynamicHMC.jl

A struct holds the data, and calling it with the parameters `θ` returns the log density. The transformation has the constraints of the parameters.

```julia
using ARMModeling, DynamicHMC, TransformVariables

kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)

struct OnePredictor
    y::Vector{Float64}
    x::Vector{Float64}
end

function (m::OnePredictor)(θ)
    (; a, b, sigma) = θ
    sum(logpdf(Normal(a + b * m.x[i], sigma), m.y[i]) for i in eachindex(m.y))
end

t = as((a = asℝ, b = asℝ, sigma = asℝ₊))

fit = dhmc_sample(OnePredictor(kidiq.kid_score, kidiq.mom_iq), t)
dhmc_summary(fit)
post = posterior_df(fit)
```

## Turing.jl

```julia
using ARMModeling, Turing, MCMCChains

kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)

@model function one_predictor(y, x)
    a ~ Flat()
    b ~ Flat()
    sigma ~ FlatPos(0.0)
    for i in eachindex(y)
        y[i] ~ Normal(a + b * x[i], sigma)
    end
end

fit = turing_sample(one_predictor(kidiq.kid_score, kidiq.mom_iq))
turing_summary(fit)
post = posterior_df(fit)
```

Stan's `ordered` is `ordered` of Bijectors.jl: `using Turing.Bijectors: ordered`.

## Comparing with Stan

After `using CmdStan`, `compare_with_stan` runs the Stan version of a model and puts its posterior next to DynamicHMC or Turing draws; see [`compare_with_stan`](@ref).
