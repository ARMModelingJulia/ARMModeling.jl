using ARMModeling
using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]
using Test

@testset "ARMModeling" begin
    @testset "data" begin
        kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
        @test nrow(kidiq) == 434
        @test names(kidiq) == ["kid_score", "mom_hs", "mom_iq", "mom_work", "mom_age"]
        # Least squares for kid_score ~ mom_iq, as in section 3.1 of the book
        b = [ones(434) kidiq.mom_iq] \ kidiq.kid_score
        @test b ≈ [25.8, 0.61] rtol = 0.01

        # Every csv file in data/ reads
        for (root, _, files) in walkdir(arm_datadir()), f in files
            endswith(f, ".csv") || continue
            @testset "$(relpath(joinpath(root, f), arm_datadir()))" begin
                @test nrow(CSV.read(joinpath(root, f), DataFrame)) > 0
            end
        end
    end

    @testset "jitter" begin
        Random.seed!(1)
        x = [jitter(1.0) for _ in 1:1000]
        @test all(0.5 .<= x .<= 1.5)
        @test all(abs.(jitter.(zeros(100), 0.1)) .<= 0.1)
    end

    include(joinpath(@__DIR__, "test_functions.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
end
