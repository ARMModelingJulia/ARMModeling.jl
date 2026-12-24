# Results of the notebook runs

The table in [docs/src/results.md](../docs/src/results.md) comes from these files. `compare.jl` runs one notebook of ARMCmdStanPluto and compares the Stan estimates with least squares (`lm`), maximum likelihood (`glm`) or REML (`MixedModels.jl`) estimates of the same models, which were checked against the output of the book's R scripts.

`<chapter>.txt` holds, for each model:

* the posterior mean of each regression coefficient, the reference estimate with its standard error, and z = (Stan mean − reference estimate) / standard error;
* the largest R_hat over all parameters.

Run on Linux with Julia 1.13.5 and CmdStan 2.40.0, on 24 December 2026. The runs have no fixed seed, so new runs differ slightly.

To run a chapter again, with the three projects cloned in `~/.julia/dev`:

```
$ cd ~/.julia/dev/ARMModeling/results
$ julia --project=$HOME/.julia/dev/ARMCmdStanPluto compare.jl 03
```
