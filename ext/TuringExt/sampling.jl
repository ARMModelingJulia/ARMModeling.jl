# Sampling a model with Turing.jl. The docstring is with the stub in src/samplers/turing.jl.

function turing_sample(model::DynamicPPL.Model; sampler = NUTS(1000, 0.8), ndraws::Integer = 1000,
        nchains::Integer = 4, rng::AbstractRNG = Random.default_rng(), ensemble = MCMCSerial(),
        init = nothing, progress::Bool = false, kwargs...)
    check_tape(model, sampler)
    kw = isnothing(init) ? (; kwargs...) :
        (; initial_params = initial_params(init, nchains), kwargs...)
    sample(rng, model, sampler, ensemble, ndraws, nchains; chain_type = Chains, progress, kw...)
end

initial_params(init, nchains) = fill(InitFromParams(init), nchains)
function initial_params(init::AbstractVector, nchains)
    length(init) == nchains ||
        throw(ArgumentError("`init` has starting values for $(length(init)) chains, not $nchains"))
    InitFromParams.(init)
end
