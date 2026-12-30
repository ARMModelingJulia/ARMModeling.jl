# A compiled ReverseDiff tape is a recording of the log density at one point. It gives wrong
# gradients, without an error, for a model whose `if`s or loops depend on the parameters.

compiled_tape(sampler) =
    hasproperty(sampler, :adtype) && sampler.adtype isa AutoReverseDiff{true}

# Compare the gradient of a compiled tape with that of a newly recorded one, at two points on
# the unconstrained scale. They differ if the log density takes another branch there than
# where the tape was recorded.
function check_tape(model::DynamicPPL.Model, sampler)
    compiled_tape(sampler) || return
    logdensity(adtype) = DynamicPPL.LogDensityFunction(model, DynamicPPL.getlogjoint_internal,
        DynamicPPL.LinkAll(); adtype)
    tape = logdensity(sampler.adtype)
    fresh = logdensity(AutoReverseDiff(; compile = false))
    q = 4 .* rand(Xoshiro(1), LogDensityProblems.dimension(tape)) .- 2
    for x in (q, -q)
        ℓ, g = try
            LogDensityProblems.logdensity_and_gradient(fresh, x)
        catch e
            e isa DomainError || rethrow()
            continue
        end
        isfinite(ℓ) && all(isfinite, g) || continue
        isapprox(LogDensityProblems.logdensity_and_gradient(tape, x)[2], g; rtol = 1e-6) ||
            throw(ArgumentError("`AutoReverseDiff(; compile = true)` gives a wrong gradient " *
                "for this model: its log density has a branch that depends on the parameters. " *
                "Use `AutoReverseDiff()`, or the default `AutoForwardDiff()`."))
    end
    return
end
