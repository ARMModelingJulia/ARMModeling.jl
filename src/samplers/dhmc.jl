# DynamicHMC.jl: the result type and the functions of the DynamicHMCExt extension, which
# `using DynamicHMC` loads. Their methods are in ext/DynamicHMCExt.

"""
The result of [`dhmc_sample`](@ref): the transformation, the parameter names
in Stan's column order, one DynamicHMC result per chain and the elapsed time
of each chain in seconds (warmup included).
"""
struct DHMCResult{T,R}
    transformation::T
    names::Vector{String}
    chains::Vector{R}
    elapsed::Vector{Float64}
end

"""
    dhmc_sample(model, t; ndraws = 1000, nchains = 4, delta = 0.8, init = nothing,
                ad = :ForwardDiff, rng = default_rng(), reporter = NoProgressReport(),
                warmup_stages = …) -> DHMCResult

Sample `model` (a callable returning the log density for a NamedTuple of
parameters) with DynamicHMC's NUTS, using transformation `t` for the
constraints. The Jacobian of `t` is added by `TransformedLogDensity`, so the
model itself is written on the constrained scale, as in Stan.

Chains run one after another; `ndraws` is per chain, after warmup. The
elapsed time of each chain is kept in `elapsed` (see [`dhmc_elapsed`](@ref));
the first chain of a model also includes Julia's compilation of its code.

`delta` is the target acceptance rate of the warmup, as Stan's `delta`. A value closer to 1
gives smaller steps, which prevents divergences. `warmup_stages` replaces the whole warmup
(see `DynamicHMC.default_warmup_stages`); `delta` is not used then.

`init` is a NamedTuple of starting values for the parameters, as Stan's
`init`; every chain starts there. A vector of NamedTuples has the starting values of each
chain. By default each chain starts at a random point on the unconstrained scale, uniform
between -2 and 2, as in Stan.

As in Stan, steps to parameter values where the model throws a `DomainError` are rejected.

`ad` is the automatic differentiation backend. The default, ForwardDiff, is
fastest for models with up to a few dozen parameters. `ad = :ReverseDiff` uses
ReverseDiff with a compiled tape, which is much faster for models with
hundreds of parameters; a compiled tape is only valid when the log density has
no `if`s or loops whose path depends on the parameter values. That also holds for the
transformation: use [`as_interval`](@ref)`(a, b)` in the place of `as(Real, a, b)`, which has
such a branch. Each chain first checks the gradient at two points, and throws an error if the
compiled tape is not valid there.

Needs `using DynamicHMC`.
"""
function dhmc_sample end

"""
    draws_array(r::DHMCResult) -> Array{Float64,3}
    draws_array(chn::Chains) -> Array{Float64,3}

The draws of the parameters (on the constrained scale) as a `draws × chains × parameters`
array, parameters in the order of `posterior_df`.

Needs `using DynamicHMC` for a `DHMCResult`, and `using Turing, MCMCChains` for `Chains`.
"""
function draws_array end

"""
    tree_summary(r::DHMCResult)

DynamicHMC's summary of the NUTS tree statistics (acceptance rate, tree
depth, divergences), over all chains.

Needs `using DynamicHMC`.
"""
function tree_summary end

"""
    OrderedVector(n)

Transform `n` real numbers to an increasing vector of length `n`, as Stan's
`ordered[n]`: `y[1] = x[1]`, `y[i] = y[i-1] + exp(x[i])`. Use it in `as`, e.g.
`as((cutpoints = OrderedVector(6),))`.

Needs `using DynamicHMC`.
"""
function OrderedVector end

"""
    as_interval(a, b)

The transformation of a parameter between `a` and `b`, as Stan's `<lower=a, upper=b>`. It is
the same as TransformVariables' `as(Real, a, b)`, but that one has a branch for the sign of its
argument, so a compiled ReverseDiff tape gives a wrong gradient. Use this one with
`dhmc_sample(…; ad = :ReverseDiff)`.

### Example
```julia
t = as((mu = asℝ, rho = as_interval(-1, 1)))
```

Needs `using DynamicHMC`.
"""
function as_interval end

"""
    dhmc_summary(r::DHMCResult, pars = nothing) -> DataFrame
    dhmc_summary(post::DataFrame, pars = nothing; nchains = 4) -> DataFrame

Mean, standard deviation, bulk ESS and R̂ per parameter element. The second method does the
same for a table of draws with the chains stacked, as `posterior_df(r)` returns it, so
columns computed from the draws (transformed parameters, generated quantities) can be
summarized too.

`pars` (Symbols or Strings) selects parameters. A name selects the scalar of that name and
every element of a container (`:b` selects `"b.1"`, `"b.2"`, …), in the order of `pars`.
"""
function dhmc_summary end

function dhmc_summary(post::DataFrame, pars = nothing; nchains::Integer = 4)
    A = reshape(Matrix{Float64}(post), nrow(post) ÷ nchains, nchains, ncol(post))
    summary_df(A, names(post), pars)
end

"""
    dhmc_elapsed(r::DHMCResult) -> Float64
    dhmc_elapsed(post::DataFrame) -> Union{Float64, Missing}

The elapsed time in seconds of all chains of a DynamicHMC run (they run one
after another). `posterior_df(r)` keeps it as the metadata `"dhmc_elapsed"`
of the DataFrame, so it can be found from the draws; `missing` for a DataFrame
without it, e.g. draws from a prior.
"""
dhmc_elapsed(r::DHMCResult) = sum(r.elapsed)
dhmc_elapsed(post::DataFrame) = metadata(post, "dhmc_elapsed", missing)

export
    DHMCResult,
    dhmc_sample,
    draws_array,
    dhmc_summary,
    tree_summary,
    dhmc_elapsed,
    OrderedVector,
    as_interval
