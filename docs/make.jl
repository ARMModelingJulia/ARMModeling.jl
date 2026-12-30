using Documenter, ARMModeling

# Load the packages that activate ARMModeling.jl's extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, CairoMakie

makedocs(
    modules = [ARMModeling; [Base.get_extension(ARMModeling, e)
        for e in (:CmdStanExt, :MakieExt)]],
    format = Documenter.HTML(; prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    authors = "Rob J Goedman and contributors.",
    sitename = "ARMModeling.jl",
    repo = Remotes.GitHub("ARMModelingJulia", "ARMModeling.jl"),
    pages = [
        "Home" => "index.md",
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
