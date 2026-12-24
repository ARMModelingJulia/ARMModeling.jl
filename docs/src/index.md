# ARMModeling.jl

[*Data Analysis Using Regression and Multilevel/Hierarchical Models*](http://www.stat.columbia.edu/~gelman/arm/) (ARM) by Andrew Gelman and Jennifer Hill teaches regression and multilevel modeling through worked examples, with R and BUGS code. The [ARMModelingJulia](https://github.com/ARMModelingJulia) organization translates those examples to Julia, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

ARMModeling.jl is the shared base: it holds the ARM datasets ([`arm_datadir`](@ref)) and the functions the notebooks share. Each notebook project has a support package that re-exports ARMModeling.jl and adds only the code for its own sampler.

| Project | Sampler | Support package |
|:--|:--|:--|
| [ARMCmdStanPluto.jl](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [ARMCmdStanPlutoSupport.jl](https://github.com/ARMModelingJulia/ARMCmdStanPlutoSupport.jl) |

Projects for DynamicHMC.jl and Turing.jl are planned.

## License

The code in this package is released under the [MIT License](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/LICENSE.md). The data files in `data/` come from the examples on the book's website and remain under the terms of their original sources; [data/README.md](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/data/README.md) lists them.
