# Testing the notebooks

A notebook project's `test/runtests.jl` runs its notebooks from top to bottom, each in its own Julia process, and records one test per notebook. It checks that every cell runs without an error; it does not check plots, and it does not compare results; those comparisons are in [Results per chapter](@ref).

```
$ cd ~/.julia/dev/ARMCmdStanPluto
$ julia --project=. test/runtests.jl
```

The cells run in the order in which they are saved in the file, not in Pluto's dependency order, so a cell must come after the cells it uses.

Environment variables control the run:

| Variable | Meaning | Default |
|:--|:--|:--|
| `ARM_NOTEBOOKS` | only notebooks whose path contains this text; several texts separated by commas | all |
| `ARM_NTASKS` | notebooks run at the same time | 4 |
| `ARM_TIMEOUT` | seconds allowed per notebook | 1200 |

Put them in front of the command to set them for that run only.

### ARM\_NOTEBOOKS: select notebooks

A notebook runs if its path below `notebooks/` contains the given text. Upper and lower case matter. Several texts are separated by commas; a notebook then needs to match only one of them. Chapter 3, and chapters 4, 5 and 12:

```
$ ARM_NOTEBOOKS="ARM/03" julia --project=. test/runtests.jl
$ ARM_NOTEBOOKS="ARM/04,ARM/05,ARM/12" julia --project=. test/runtests.jl
```

Include the folder, as in `ARM/12`: the text `12` alone matches any path with 12 in it. If no notebook matches, the script stops with an error.

### ARM\_NTASKS: notebooks at the same time

Each notebook is a separate Julia process, so running fewer at a time needs less memory:

```
$ ARM_NTASKS=1 julia --project=. test/runtests.jl
```

### ARM\_TIMEOUT: time per notebook

A notebook that takes longer is stopped and counts as a failure. This allows 40 minutes:

```
$ ARM_TIMEOUT=2400 julia --project=. test/runtests.jl
```

### From the Julia REPL

Where the shell has no `NAME=value command` form, as on Windows, set the variables in Julia. Start it with `julia --project=.` in the project's folder:

```julia
withenv("ARM_NOTEBOOKS" => "ARM/04,ARM/05", "ARM_NTASKS" => "2") do
    include("test/runtests.jl")
end
```

## On GitHub

The project's *Notebooks* workflow runs the same script every Sunday, and can be started by hand from the project's [Actions page](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl/actions).

## Tests of the package

ARMModeling.jl has its own tests, of its data, its functions and the use of each sampler. The tests of the shared functions are in [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl). Run them from the package's folder:

```
$ cd ~/.julia/dev/ARMModeling
$ julia --project=. -e 'using Pkg; Pkg.test()'
```

The tests that need CmdStan run only when `CMDSTAN` is set.
