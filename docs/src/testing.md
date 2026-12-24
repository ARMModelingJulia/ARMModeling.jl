# Testing the notebooks

A notebook project's `test/runtests.jl` runs its notebooks from top to bottom, each in its own Julia process, and records one test per notebook. It checks that every cell runs without an error; it does not check plots, and it does not compare results with the book.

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

For example, chapters 3 and 12, one at a time:

```
$ ARM_NOTEBOOKS="ARM/03,ARM/12" ARM_NTASKS=1 julia --project=. test/runtests.jl
```

If no notebook matches, the script stops with an error.
