# The functions that only the ARM notebooks use

# A regression fit, as far as compare_estimates needs one
struct FakeFit <: StatsBase.RegressionModel end
StatsBase.coef(::FakeFit) = [1.0, 2.0]
StatsBase.stderror(::FakeFit) = [0.5, 0.1]
StatsBase.coefnames(::FakeFit) = ["(Intercept)", "x"]

@testset "compare_estimates" begin
    post = DataFrame("a" => [0.0, 1.0, 2.0, 3.0], "b.1" => [2.0, 2.1, 2.2, 2.1])
    t = compare_estimates(FakeFit(), post)
    @test t.coefficient == ["(Intercept)", "x"]
    @test t.stan_mean == [1.5, 2.1]
    @test t.z == [1.0, 1.0]
    @test compare_estimates(FakeFit(), post, [:a, "b.1"]) == t
    @test_throws ArgumentError compare_estimates(FakeFit(), post, [:a])
    d = compare_estimates(FakeFit(), post; label = "dhmc")
    @test names(d) == ["coefficient", "estimate", "se", "dhmc_mean", "dhmc_sd", "z"]
    @test Matrix(d) == Matrix(t)
end

@testset "binary data" begin
    @test all(0 .<= [jitter_binary(0) for _ in 1:100] .<= 0.05)
    @test all(0.95 .<= [jitter_binary(1) for _ in 1:100] .<= 1)
    b = binned_residuals(1:100, repeat([1.0, -1.0], 50); nbins = 4)
    @test b.n == fill(25, 4)
    @test b.xbar == [13.0, 38.0, 63.0, 88.0]
    @test b.ybar ≈ [0.04, -0.04, 0.04, -0.04]
    @test binned_residuals([1, 1, 1, 2], [1.0, 2, 3, 4]; nbins = 2).n == [3, 1]
end

@testset "minnesota_radon" begin
    houses, counties = minnesota_radon()
    @test size(houses) == (919, 5)
    @test size(counties) == (85, 4)
    @test counties.name[1:2] == ["AITKIN", "ANOKA"]
    @test counties.n[1:2] == [4, 52]
    @test sum(counties.n) == 919
    @test counties.log_uranium[1] ≈ -0.689048 atol = 1e-6
    @test all(1 .<= houses.month .<= 12)
end
