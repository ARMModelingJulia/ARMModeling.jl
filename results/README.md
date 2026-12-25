# Results of the notebook runs

The table in [docs/src/results.md](../docs/src/results.md) comes from these files:

* `<chapter>.txt`: the CmdStan notebooks against the estimates of the R scripts;
* `dhmc/<chapter>_cmp.csv`: the DynamicHMC models against Stan;
* [timings/](timings/README.md): the time of every fit, with Stan and with DynamicHMC.

`timing_summary.jl` writes the last three columns of the table.

## The CmdStan notebooks against R

`compare.jl` runs one notebook of ARMCmdStanPluto and compares the Stan estimates with least squares (`lm`), maximum likelihood (`glm`) or REML (`MixedModels.jl`) estimates of the same models, which were checked against the output of the book's R scripts.

`<chapter>.txt` holds, for each model:

* the posterior mean of each regression coefficient, the reference estimate with its standard error, and z = (Stan mean − reference estimate) / standard error;
* the largest R_hat over all parameters.

Run on Linux with Julia 1.13.5 and CmdStan 2.40.0, on 24 December 2026. The runs have no fixed seed, so new runs differ slightly.

To run a chapter again, with the three projects cloned in `~/.julia/dev`:

```
$ cd ~/.julia/dev/ARMModeling/results
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto compare.jl 03
```

## DynamicHMC against Stan

`compare_dhmc.jl` runs one notebook of ARMDHMCPluto with its comparison with Stan. `dhmc/<chapter>_cmp.csv` has a line for each parameter of every model: the posterior mean and standard deviation with DynamicHMC and with Stan, and z = (mean − mean_Stan) / sd_Stan. Run on Linux with Julia 1.13.5, DynamicHMC.jl 3.6.2 and CmdStan 2.40.0, on 25 December 2026, without a fixed seed.

```
$ julia --project=$HOME/.julia/dev/ARMDHMCPluto compare_dhmc.jl 03
```

It needs CmdStan.jl in your default environment.
