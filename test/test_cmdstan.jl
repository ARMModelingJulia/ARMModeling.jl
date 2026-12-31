@testset "CmdStan.jl" begin
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) !== nothing
    @test cmdstan_info().armmodeling == pkgversion(ARMModeling)
    if haskey(ENV, "CMDSTAN")
        # Section 3.1: kid_score ~ mom_iq
        kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
        m = StanModel("kidiq", "
            data { int N; vector[N] x; vector[N] y; }
            parameters { real a; real b; real<lower=0> sigma; }
            model { y ~ normal(a + b * x, sigma); }")
        fit = stan(m, Sample(); data = (N = nrow(kidiq), x = kidiq.mom_iq, y = kidiq.kid_score), seed = 1)
        post = posterior_df(fit)
        @test names(post) == ["a", "b", "sigma"]
        @test mean(post.a) ≈ 25.8 atol = 1.0
        @test mean(post.b) ≈ 0.61 atol = 0.02
        @test mean(post.sigma) ≈ 18.3 atol = 0.3
    else
        @info "CMDSTAN not set: skipping the CmdStan.jl tests"
    end
end
