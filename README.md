# ARMModeling.jl

[![CI](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/ARMModelingJulia/ARMModeling.jl/actions/workflows/CI.yml)

## Purpose

[*Data Analysis Using Regression and Multilevel/Hierarchical Models*](http://www.stat.columbia.edu/~gelman/arm/) (ARM) by Andrew Gelman and Jennifer Hill teaches regression and multilevel modeling through worked examples, with R and BUGS code. The [ARMModelingJulia](https://github.com/ARMModelingJulia) organization translates those examples to Julia, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

ARMModeling.jl is the shared base: it holds the ARM datasets (`arm_datadir`) and the functions the notebooks share (`posterior_df`, `model_summary`, `link`, `lppd`, `psisloo`, the plotting functions, …). The functions started in [RegressionAndOtherStories.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl); this package keeps its own copy, so changes made here don't affect the notebooks of the other books.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [ARMCmdStanPluto.jl](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) |

Projects for [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) and [Turing.jl](https://github.com/TuringLang/Turing.jl) are planned.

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

* [Results per chapter](docs/src/results.md): how the notebooks compare with the book's R scripts;
* [Open items per chapter](docs/src/open_items.md): what is missing, and what differs from the book;
* [Testing the notebooks](docs/src/testing.md);
* [Acknowledgements](docs/src/acknowledgements.md) and [References](docs/src/references.md);
* [Functions](docs/src/functions.md): the docstrings;
* [data/README.md](data/README.md): the datasets.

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
