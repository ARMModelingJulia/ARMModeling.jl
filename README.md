# ARMModeling.jl

![Lifecycle](https://img.shields.io/badge/lifecycle-active-green.svg)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://armmodelingjulia.github.io/ARMModeling.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://armmodelingjulia.github.io/ARMModeling.jl/dev)
[![CI](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/ARMModelingJulia/ARMModeling.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/ARMModelingJulia/ARMModeling.jl)

## Purpose

[*Data Analysis Using Regression and Multilevel/Hierarchical Models*](http://www.stat.columbia.edu/~gelman/arm/) (ARM) by Andrew Gelman and Jennifer Hill teaches regression and multilevel modeling through worked examples, with R and BUGS code.

The [ARMModelingJulia](https://github.com/ARMModelingJulia) organization translates those examples to Julia, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

ARMModeling.jl is the shared base: it holds the ARM datasets (`arm_datadir`) and the functions all three notebook projects use. Each project's support package re-exports it and adds only the code for its own sampler.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [ARMCmdStanPluto.jl](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) |
| [ARMDHMCPluto.jl](https://github.com/ARMModelingJulia/ARMDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [ARMDHMCPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMDHMCPlutoSupport.jl) |
| [ARMTuringPluto.jl](https://github.com/ARMModelingJulia/ARMTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [ARMTuringPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMTuringPlutoSupport.jl) |

The CmdStan project covers chapters 2 to 14 and 16 to 25, not all of them completely; chapter 15 has no R scripts. The DynamicHMC project has the same chapters except 2 and 11, which have no Stan models; the Turing project has them all.

## Running the notebooks

Install a notebook project, not this package: the project brings in its support package and ARMModeling.jl. The [ARMCmdStanPluto.jl README](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl#usage), the [ARMDHMCPluto.jl README](https://github.com/ARMModelingJulia/ARMDHMCPluto.jl#usage) and the [ARMTuringPluto.jl README](https://github.com/ARMModelingJulia/ARMTuringPluto.jl#usage) show the steps.

## Using ARMModeling.jl on its own

ARMModeling.jl is in Julia's General registry and needs Julia 1.11 or later:

```julia
using Pkg
Pkg.add("ARMModeling")

using ARMModeling
kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
```

The code for a sampler loads with its packages:

* `using ARMModeling, CmdStan`
* `using ARMModeling, DynamicHMC, TransformVariables`
* `using ARMModeling, Turing, MCMCChains`

[Using a sampler](https://armmodelingjulia.github.io/ARMModeling.jl/dev/samplers/) has an example of each. `trankplot` and `plot_chains` need Makie or CairoMakie.

From version 0.2 on, this package has the code of the three support packages itself. The notebooks still load the support packages, until they are switched.

## Documentation

The [documentation](https://armmodelingjulia.github.io/ARMModeling.jl/dev/) has these pages:

* [Using a sampler](https://armmodelingjulia.github.io/ARMModeling.jl/dev/samplers/): CmdStan.jl, DynamicHMC.jl and Turing.jl with ARMModeling.jl;
* [Results per chapter](https://armmodelingjulia.github.io/ARMModeling.jl/dev/results/): the CmdStan notebooks against the book's R scripts, DynamicHMC against Stan, and the sampling times;
* [Open items per chapter](https://armmodelingjulia.github.io/ARMModeling.jl/dev/open_items/): what is missing, and what differs from the book;
* [Testing the notebooks](https://armmodelingjulia.github.io/ARMModeling.jl/dev/testing/);
* [Acknowledgements](https://armmodelingjulia.github.io/ARMModeling.jl/dev/acknowledgements/) and [References](https://armmodelingjulia.github.io/ARMModeling.jl/dev/references/);
* [Functions](https://armmodelingjulia.github.io/ARMModeling.jl/dev/functions/): the docstrings.

[data/README.md](data/README.md) lists the datasets. The support packages have their own documentation: [ARMCmdStanPlutoSupport.jl](https://armmodelingjulia.github.io/ARMCmdStanPlutoSupport.jl/dev/) and [ARMDHMCPlutoSupport.jl](https://armmodelingjulia.github.io/ARMDHMCPlutoSupport.jl/dev/).

The packages follow the [Guidelines for a book suite](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/guidelines/) of StatisticalRethinking.jl.

## License

The code in this package is released under the [MIT License](LICENSE.md). The data files in `data/` come from the [examples on the book's website](http://www.stat.columbia.edu/~gelman/arm/examples/) and remain under the terms of their original sources; [data/README.md](data/README.md) lists them.

## Acknowledgements

Of course, without the excellent textbook by Andrew Gelman and Jennifer Hill, and their examples and data, this package would not have been possible.

## Questions and issues

Please open an [issue](https://github.com/ARMModelingJulia/ARMModeling.jl/issues) for problems or questions. Pull requests are welcome.

## References

* [Gelman, Hill: Data Analysis Using Regression and Multilevel/Hierarchical Models](http://www.stat.columbia.edu/~gelman/arm/)
* [Gelman, Hill, Vehtari: Regression and Other Stories](https://avehtari.github.io/ROS-Examples/)
