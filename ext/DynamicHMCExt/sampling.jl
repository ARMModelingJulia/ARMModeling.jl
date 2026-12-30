# Sampling a model with DynamicHMC.jl, and the diagnostics of the result. The docstrings
# are with the function stubs in src/samplers/dhmc.jl.

# As in Stan, a step to parameter values where the model throws a `DomainError` (such as a
# standard deviation that overflows to `Inf`, or `NaN`) is rejected: the log density is -Inf there.
struct RejectDomainErrors{L}
    ℓ::L
end

LogDensityProblems.capabilities(::Type{RejectDomainErrors{L}}) where {L} =
    LogDensityProblems.capabilities(L)
LogDensityProblems.dimension(p::RejectDomainErrors) = LogDensityProblems.dimension(p.ℓ)
function LogDensityProblems.logdensity_and_gradient(p::RejectDomainErrors, q)
    try
        LogDensityProblems.logdensity_and_gradient(p.ℓ, q)
    catch e
        e isa DomainError || rethrow()
        (-Inf, zeros(length(q)))
    end
end

# A random starting point on the unconstrained scale, uniform between -2 and 2. As in Stan,
# up to 100 points are tried until the log density and its gradient are finite.
function random_start(rng, ∇ℓ)
    for _ in 1:100
        q = 4 .* rand(rng, LogDensityProblems.dimension(∇ℓ)) .- 2
        ℓq, g = LogDensityProblems.logdensity_and_gradient(∇ℓ, q)
        isfinite(ℓq) && all(isfinite, g) && return q
    end
    error("No starting point with a finite log density and gradient in 100 attempts. " *
          "Check the model, or set starting values with `init`.")
end

# Compare the gradient of the compiled tape with that of a newly recorded one. They differ if
# the log density takes another branch at `q` than where the tape was recorded.
function check_tape(ℓ, ∇ℓ, q)
    ℓq, g = LogDensityProblems.logdensity_and_gradient(∇ℓ, q)
    isfinite(ℓq) && all(isfinite, g) || return
    new = try
        ReverseDiff.gradient(x -> LogDensityProblems.logdensity(ℓ, x), q)
    catch e
        e isa DomainError || rethrow()
        return
    end
    isapprox(g, new; rtol = 1e-6) || throw(ArgumentError(
        "`ad = :ReverseDiff` gives a wrong gradient for this model: its log density has a " *
        "branch that depends on the parameters. Use `as_interval(a, b)` in the place of " *
        "`as(Real, a, b)`, or `ad = :ForwardDiff`."))
    return
end

function dhmc_sample(model, t; ndraws::Integer = 1000, nchains::Integer = 4,
        rng::AbstractRNG = Random.default_rng(), ad = :ForwardDiff,
        reporter = NoProgressReport(), delta::Real = 0.8,
        warmup_stages = default_warmup_stages(;
            stepsize_adaptation = DualAveraging(; δ = Float64(delta))),
        init = nothing)
    init isa AbstractVector && length(init) != nchains &&
        throw(ArgumentError("`init` has starting values for $(length(init)) chains, not $nchains"))
    ℓ = TransformedLogDensity(t, model)
    # ReverseDiff with a compiled tape: much faster for models with many parameters,
    # valid when the log density has no branches that depend on the parameter values
    ∇ℓ = RejectDomainErrors(ad === :ReverseDiff ?
        ADgradient(:ReverseDiff, ℓ; compile = Val(true), x = zeros(TransformVariables.dimension(t))) :
        ADgradient(ad, ℓ))
    start(chain) =
        isnothing(init) ? random_start(rng, ∇ℓ) :
        collect(Float64, TransformVariables.inverse(t, init isa AbstractVector ? init[chain] : init))
    check(q) = ad === :ReverseDiff && check_tape(ℓ, ∇ℓ, q)
    elapsed = Float64[]
    chains = map(1:nchains) do chain
        t0 = time_ns()
        q = start(chain)
        check(q); check(-q)
        initialization = (; q)
        ch = mcmc_with_warmup(rng, ∇ℓ, ndraws; reporter, warmup_stages, initialization)
        push!(elapsed, (time_ns() - t0) / 1e9)
        ch
    end
    x = first(chains).posterior_matrix[:, 1]
    names = flat_names(TransformVariables.transform(t, x))
    DHMCResult(t, names, chains, elapsed)
end

function draws_array(r::DHMCResult)
    nd = size(first(r.chains).posterior_matrix, 2)
    A = Array{Float64}(undef, nd, length(r.chains), length(r.names))
    for (c, ch) in enumerate(r.chains), d in 1:nd
        A[d, c, :] = flat_values(TransformVariables.transform(r.transformation, ch.posterior_matrix[:, d]))
    end
    A
end

dhmc_summary(r::DHMCResult, pars = nothing) =
    summary_df(draws_array(r), r.names, pars)

tree_summary(r::DHMCResult) =
    DynamicHMC.Diagnostics.summarize_tree_statistics(
        reduce(vcat, [ch.tree_statistics for ch in r.chains]))
