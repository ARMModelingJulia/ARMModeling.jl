# ARMModeling.jl

![Lifecycle](https://img.shields.io/badge/lifecycle-active-green.svg)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://armmodelingjulia.github.io/ARMModeling.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://armmodelingjulia.github.io/ARMModeling.jl/dev)
[![CI](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/ARMModelingJulia/ARMModeling.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/ARMModelingJulia/ARMModeling.jl)

## Purpose

[*Data Analysis Using Regression and Multilevel/Hierarchical Models*](http://www.stat.columbia.edu/~gelman/arm/) (ARM) by Andrew Gelman and Jennifer Hill teaches regression and multilevel modeling through worked examples, with R and BUGS code. The [ARMModelingJulia](https://github.com/ARMModelingJulia) organization translates those examples to Julia, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

ARMModeling.jl is the shared base: it holds the ARM datasets (`arm_datadir`) and the functions the notebooks share (`posterior_df`, `model_summary`, `link`, `lppd`, `psisloo`, the plotting functions, …). The functions started in [RegressionAndOtherStories.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl); this package keeps its own copy, so changes made here don't affect the notebooks of the other books.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [ARMCmdStanPluto.jl](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) |
| [ARMDHMCPluto.jl](https://github.com/ARMModelingJulia/ARMDHMCPluto.jl) (chapter 3) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [ARMDHMCPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMDHMCPlutoSupport.jl) |

The other chapters of the DynamicHMC project will follow.

## Running the notebooks

Install a notebook project, not this package: the project brings in its support package and ARMModeling.jl. The [ARMCmdStanPluto.jl README](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl#usage) shows the steps.

## Using ARMModeling.jl on its own

The package is not registered yet. With a clone in `~/.julia/dev/ARMModeling`:

```julia
using Pkg
Pkg.develop(path = expanduser("~/.julia/dev/ARMModeling"))

using ARMModeling
kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
```

`posterior_df`, `fit_summary`, `distr` and `loglik` have methods for CmdStan.jl results once CmdStan.jl is loaded; `trankplot` and `plot_chains` need Makie or CairoMakie.

## Documentation

The [documentation](https://armmodelingjulia.github.io/ARMModeling.jl/dev/) has these pages:

* [Results per chapter](https://armmodelingjulia.github.io/ARMModeling.jl/dev/results/): how the notebooks compare with the book's R scripts;
* [Open items per chapter](https://armmodelingjulia.github.io/ARMModeling.jl/dev/open_items/): what is missing, and what differs from the book;
* [Timings of the Stan models](https://armmodelingjulia.github.io/ARMModeling.jl/dev/timings/): sampling time and effective sample size per second;
* [Testing the notebooks](https://armmodelingjulia.github.io/ARMModeling.jl/dev/testing/);
* [Acknowledgements](https://armmodelingjulia.github.io/ARMModeling.jl/dev/acknowledgements/) and [References](https://armmodelingjulia.github.io/ARMModeling.jl/dev/references/);
* [Functions](https://armmodelingjulia.github.io/ARMModeling.jl/dev/functions/): the docstrings.

[data/README.md](data/README.md) lists the datasets. The support package has [its own documentation](https://armmodelingjulia.github.io/ARMCmdStanPlutoSupport.jl/dev/).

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
