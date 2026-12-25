"""
    compare_estimates(m, post, pars = nothing; digits = 3, label = "stan") -> DataFrame

Coefficients of a fitted regression `m` (`lm`, `glm` or `MixedModel`) next to the posterior
draws of the same model: `estimate` and `se` from `m`, `stan_mean` and `stan_sd` from the
columns of `post`, and `z`, the difference of the two in standard errors.

`pars` names the columns of `post` in the order of the coefficients. The default is `a` for
the intercept, followed by `b.1`, `b.2`, ….

`label` names the sampler in the column names: `label = "dhmc"` gives `dhmc_mean` and
`dhmc_sd`.
"""
function compare_estimates(m, post::DataFrame, pars = nothing; digits = 3, label = "stan")
    est, se = coef(m), stderror(m)
    cols = isnothing(pars) ? ["a"; ["b.$i" for i in 1:(length(est) - 1)]] : string.(pars)
    length(cols) == length(est) ||
        throw(ArgumentError("$(length(est)) coefficients, but $(length(cols)) parameters"))
    means = [mean(post[!, c]) for c in cols]
    DataFrame(
        "coefficient" => coefnames(m),
        "estimate" => round.(est; digits),
        "se" => round.(se; digits),
        "$(label)_mean" => round.(means; digits),
        "$(label)_sd" => round.([std(post[!, c]) for c in cols]; digits),
        "z" => round.((means .- est) ./ se; digits = 2))
end

export
    compare_estimates
