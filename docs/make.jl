using Documenter, ARMModeling

# Load the packages that activate ARMModeling.jl's extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, CairoMakie, DynamicHMC, Turing, MCMCChains

makedocs(
    modules = [ARMModeling; [Base.get_extension(ARMModeling, e)
        for e in (:CmdStanExt, :DynamicHMCExt, :TuringExt, :MakieExt)]],
    format = Documenter.HTML(; prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    authors = "Rob J Goedman and contributors.",
    sitename = "ARMModeling.jl",
    repo = Remotes.GitHub("ARMModelingJulia", "ARMModeling.jl"),
    pages = [
        "Home" => "index.md",
        "Using a sampler" => "samplers.md",
        "Results per chapter" => "results.md",
        "Timing rerun" => "timing_rerun.md",
        "Open items per chapter" => "open_items.md",
        "Testing the notebooks" => "testing.md",
        "Notebook file format" => "notebook_format.md",
        "Acknowledgements" => "acknowledgements.md",
        "References" => "references.md",
        "Functions" => "functions.md",
    ],
    checkdocs = :exports,
)

deploydocs(
    repo = "github.com/ARMModelingJulia/ARMModeling.jl.git",
    devbranch = "main",
    push_preview = true,
)
