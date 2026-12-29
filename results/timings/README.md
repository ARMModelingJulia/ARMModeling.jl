# Timings of the Stan models

The time columns in [docs/src/results.md](../../docs/src/results.md), with the totals per chapter, come from these files. [table.md](table.md) has a line for every fit, and describes the machine and the settings.

* `<chapter>_runs.csv`: one line for each run. `line` is the line of the notebook that makes the call, and `fit` the variable the result is assigned to. A number at the end (`_2`) means that the same line ran again, for example in a loop, or that the name was used before.
* `<chapter>_builds.csv`: the time to build each Stan program.
* `summary.csv`: one line for each fit, with the medians over the seeds.
* `dhmc/<chapter>_runs.csv` and `dhmc/summary.csv`: the same for the DynamicHMC models of ARMDHMCPluto.jl. A fit has the name it has in the CmdStan notebook. `compile_s` is the time Julia takes to compile the model at its first run, which is not part of the other times.
* `turing/<chapter>_runs.csv` and `turing/summary.csv`: the same for the Turing.jl models of [ARMTuringPluto.jl](https://github.com/ARMModelingJulia/ARMTuringPluto.jl). The time of a chain includes recording its ReverseDiff tape. `max_treedepth` counts the iterations that reached a tree depth of 10.

Some columns of the runs:

| Column | Meaning |
|:--|:--|
| `wall_s` | the whole call of `stan`, with writing the data, starting CmdStan and writing the draws |
| `warmup_max_s`, `sampling_max_s`, `total_max_s` | the slowest chain |
| `sampling_sum_s`, `total_sum_s` | the sum over the chains |
| `ess_bulk_min`, `ess_bulk_median`, `ess_tail_min` | over the variables in the `parameters` block |
| `leapfrog_steps` | gradient evaluations of all chains together, without warmup |
| `max_treedepth` | iterations that reached the maximum tree depth |
| `load_before` | the load of the machine just before the run |

`us_per_leapfrog` in `summary.csv` is `sampling_sum_s` divided by `leapfrog_steps`, in microseconds.

To time a chapter again, and then write the summary:

```
$ cd ~/.julia/dev/ARMModeling/results
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing.jl 03
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing_summary.jl
```

The DynamicHMC models have their own script. Julia needs a thread for each of the four chains:

```
$ julia -t 4 --project=$HOME/.julia/dev/ARMDHMCPluto timing_dhmc.jl 03
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing_summary.jl
```

The script for the Turing.jl models works the same way:

```
$ julia -t 4 --project=$HOME/.julia/dev/ARMTuringPluto timing_turing.jl 03
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto timing_summary.jl
```

In the notebooks the chains of Turing.jl run one after another; the script runs them at the same time, each in its own thread. With `ARM_TIMINGS` set to a folder it writes there instead, for a test.

The Turing times are from 28 December 2026, with `JULIA_NUM_GC_THREADS=1`. Chapters 4, 9, 10, 12, 13 and 18 ran twice, because the load of the machine was high in the first run. The files have the run with the lower median load: the second for chapters 4, 9, 10 and 12, whose totals were 11 to 30% lower than in the first, and the first for chapters 13 and 18. The draws of the two runs are the same.

Run one chapter at a time, with nothing else running. The notebook files are only read.
