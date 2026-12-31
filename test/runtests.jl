using ARMModeling
using ARMModeling: StatBookSuiteTools
using Test

# Before a sampler is loaded, an error says which package to load
@testset "Without the samplers" begin
    hint(f, args...) = try
        f(args...)
    catch e
        sprint(showerror, e)
    end
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :DynamicHMCExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :TuringExt) === nothing
    @test occursin("using CmdStan", hint(compare_with_stan, "m", "", nothing, DataFrame()))
    @test occursin("using CmdStan", hint(cmdstan_info))
    @test occursin("using DynamicHMC", hint(dhmc_sample, identity, nothing))
    @test occursin("using DynamicHMC", hint(OrderedVector, 2))
    @test occursin("using Turing, MCMCChains", hint(turing_sample, nothing))
end

using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]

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

    # What the notebooks use is exported here, and is the function of StatBookSuiteTools.jl
    @testset "shared functions" begin
        for f in (:posterior_df, :model_summary, :link, :jitter, :lppd, :psisloo, :dhmc_sample,
                :turing_sample, :compare_with_stan, :trankplot, :notebook_layout)
            @test Base.isexported(ARMModeling, f)
            @test getproperty(ARMModeling, f) === getproperty(StatBookSuiteTools, f)
        end
    end

    include(joinpath(@__DIR__, "test_functions.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
    include(joinpath(@__DIR__, "test_dhmc.jl"))
    include(joinpath(@__DIR__, "test_turing.jl"))
end
