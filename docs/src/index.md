# ARMModeling.jl

[*Data Analysis Using Regression and Multilevel/Hierarchical Models*](http://www.stat.columbia.edu/~gelman/arm/) (ARM) by Andrew Gelman and Jennifer Hill teaches regression and multilevel modeling through worked examples, with R and BUGS code. The [ARMModelingJulia](https://github.com/ARMModelingJulia) organization translates those examples to Julia, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

ARMModeling.jl is the shared base: it holds the ARM datasets ([`arm_datadir`](@ref)) and the functions the notebooks share. Each notebook project has a support package that re-exports ARMModeling.jl and adds only the code for its own sampler.

| Project | Sampler | Support package |
|:--|:--|:--|
| [ARMCmdStanPluto.jl](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) |
| [ARMDHMCPluto.jl](https://github.com/ARMModelingJulia/ARMDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [ARMDHMCPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMDHMCPlutoSupport.jl) |
| [ARMTuringPluto.jl](https://github.com/ARMModelingJulia/ARMTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [ARMTuringPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMTuringPlutoSupport.jl) |

**ARMCmdStanPluto** is the reference project. Its notebooks follow the book's R scripts: least squares and maximum likelihood fits use GLM.jl and MixedModels.jl in place of R's `lm`, `glm` and `lmer`, and Stan programs take the place of the book's Bugs models. It covers chapters 2 to 14 and 16 to 25, not all of them completely. Chapter 15 has no R scripts.

**ARMDHMCPluto** has the models of those notebooks written in Julia and sampled with DynamicHMC.jl. It covers the same chapters except 2 and 11, which have no Stan models.

**ARMTuringPluto** has the models written for Turing.jl. It covers the same chapters as ARMCmdStanPluto; the notebooks of chapters 2 and 11 are those of that project.

How the results compare with the R scripts, how the DynamicHMC and Turing models compare with those of Stan, and how long the models take, is in [Results per chapter](@ref); what is missing, and what differs from the book, is in [Open items per chapter](@ref).

## The packages

ARMModeling.jl holds the ARM datasets (`arm_datadir`, see [data/README.md](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/data/README.md)) and the functions the projects share: `model_summary`, `summary_value`, `link`, `jitter`, `lppd`, `psisloo`, `waic`, `compare_posteriors`, `notebook_layout` and the Stan-style `*_lpmf` functions (see [Functions](@ref)). Package extensions add `trankplot` and `plot_chains` (with Makie) and the code for each sampler: CmdStan.jl, DynamicHMC.jl and Turing.jl (see [Using a sampler](@ref)).

[ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) re-exports ARMModeling.jl and CmdStan.jl, so a notebook needs one `using` line. [ARMDHMCPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMDHMCPlutoSupport.jl) does the same for DynamicHMC.jl, and [ARMTuringPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMTuringPlutoSupport.jl) for Turing.jl.

From version 0.2 on, ARMModeling.jl has the code of the support packages itself. The notebooks still load the support packages, until they are switched to the extensions.

So the organization has three layers: ARMModeling.jl (datasets, shared functions, extensions), a support package for each sampler, and the notebook projects. This follows the [Guidelines for a book suite](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/guidelines/) of StatisticalRethinking.jl.

## Running the notebooks

The notebooks need Julia 1.11 or later and a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation (2.40 or later), with the environment variable `CMDSTAN` set to its folder.

1. The project looks for its support package in the folder next to it (`[sources]` in its `Project.toml`), so clone both repositories into `~/.julia/dev`, without `.jl` in the folder names, and install the project's dependencies:

   ```
   $ cd ~/.julia/dev
   $ git clone https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl.git ARMCmdStanPlutoSupport
   $ git clone https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl.git ARMCmdStanPluto
   $ cd ARMCmdStanPluto
   $ julia --project=. -e 'using Pkg; Pkg.instantiate()'
   ```

2. Start Pluto from an environment that includes it, e.g. Julia's default environment (add it once with `julia -e 'using Pkg; Pkg.add("Pluto")'`):

   ```
   $ cd notebooks
   $ julia -e 'using Pluto; Pluto.run()'
   ```

3. Pluto opens in your browser. Type `./ARM/` in the `open a file` box and pick a notebook.

To check that the notebooks run, see [Testing the notebooks](@ref).

## Using ARMModeling.jl on its own

The datasets and shared functions can be used without the notebooks. The package is in Julia's General registry:

```julia
using Pkg
Pkg.add("ARMModeling")

using ARMModeling
kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
```

## License

The code in this package is released under the [MIT License](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/LICENSE.md). The data files in `data/` come from the examples on the book's website and remain under the terms of their original sources; [data/README.md](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/data/README.md) lists them.
