# The Turing extension, loaded as in a Turing notebook
module TuringTests

using ARMModeling, Turing, MCMCChains, Test
using CmdStan: CmdStan, StanModel     # for compare_with_stan

@test Base.get_extension(ARMModeling.StatBookSuiteTools, :TuringExt) !== nothing

# Section 3.1: kid_score ~ mom_iq, with flat priors
@model function one_predictor(y, x)
    a ~ Flat()
    b ~ Flat()
    sigma ~ FlatPos(0.0)
    for i in eachindex(y)
        y[i] ~ Normal(a + b * x[i], sigma)
    end
end

@testset "Section 3.1: kid_score ~ mom_iq" begin
    kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
    chn = turing_sample(one_predictor(kidiq.kid_score, kidiq.mom_iq); rng = Xoshiro(1))
    post = posterior_df(chn)
    @test names(post) == ["a", "b", "sigma"]
    @test all(turing_summary(chn).rhat .< 1.02)
    # The book's fit: 26 + 0.6 mom_iq, residual sd 18.3
    @test mean(post.a) ≈ 25.8 atol = 1.0
    @test mean(post.b) ≈ 0.61 atol = 0.02
    @test mean(post.sigma) ≈ 18.3 atol = 0.3

    if haskey(ENV, "CMDSTAN")
        prog = "
            data { int N; vector[N] x; vector[N] y; }
            parameters { real a; real b; real<lower=0> sigma; }
            model { y ~ normal(a + b * x, sigma); }"
        res = compare_with_stan("kidiq.test", prog,
            (N = nrow(kidiq), x = kidiq.mom_iq, y = kidiq.kid_score), post; seed = 1)
        @test res.comparison.model == fill("kidiq.test", 3)
        @test all(abs.(res.comparison.z) .< 0.15)
        @test res.timing.model == "kidiq.test"
        @test res.timing.turing_s == turing_elapsed(post)
        @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        @test res.model isa StanModel
        # A second fit with the same program
        again = compare_with_stan("again", res.model,
            (N = nrow(kidiq), x = kidiq.mom_iq, y = kidiq.kid_score), post; seed = 2)
        @test again.model === res.model && again.timing.stan_compile_s == 0
    else
        @info "CMDSTAN not set: skipping the comparison with Stan"
    end
end

end # module
