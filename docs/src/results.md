# Results per chapter

How the notebooks of ARMCmdStanPluto.jl compare with the book's R scripts, chapter by chapter:

* **R scripts**: whether the least squares, `glm` and `lmer` estimates in the notebook agree with the output of the R scripts (R 4.3.3, arm 1.13-1). They were compared with that output, not with the printed book page by page.
* **Stan vs reference**: the number of Stan models compared and the largest |z| over their regression coefficients, where z = (Stan posterior mean − reference estimate) / standard error. The reference is the least squares, maximum likelihood or REML estimate of the same model.

| Chapter | R scripts | Stan vs reference: models, max \|z\| |
|:--|:--|:-:|
| 2. Concepts and methods from basic probability and statistics | agree (section 2.3; the rest is simulated) | – |
| 3. Linear regression: the basics | agree | 5, 0.05 |
| 4. Linear regression: before and after fitting the model | agree | 26, 0.03 |
| 5. Logistic regression | agree | 14, 0.15 |
| 6. Generalized linear models | agree (sections 6.2, 6.4, 6.7 and 6.8; 6.5 has simulated data) | 5, 0.08 |
| 7. Simulation of probability models and statistical inferences | agree | 5, 0.08 |
| 8. Simulation for checking statistical procedures and model fits | agree | 5, 0.04 |
| 9. Causal inference using regression on the treatment variable | agree | 16, 0.05 |
| 10. Causal inference using more advanced models | agree (sections 10.4 to 10.6; 10.3 has simulated data) | 11, 0.09 |
| 12. Multilevel linear models: the basics | agree | 5, 0.12 |
| 13. Varying slopes, non-nested models, and other complexities | agree, except the model with uranium (see below) | 4, 0.08 |
| 16. Multilevel modeling in Bugs and R: the basics | agree | 5, 0.05 |
| **Total** | | 101 |

The other chapters have no notebook yet; [Open items per chapter](@ref) lists what is missing.

The larger differences come from the priors. In chapter 5, the models in the appendix with distance and arsenic have `normal(0, 1)` priors on the coefficients, and the largest |z|, 0.15, belongs to one of them. The first multilevel models of chapters 12 and 13 have a `normal(0, 1)` prior on the mean intercept and the slope, where the book's Bugs models have nearly flat ones. The others, and those of chapter 16, have flat priors on the coefficients; the standard deviations of the models with varying slopes and of the non-nested models have half-normal priors. The other models of chapters 3 to 10 have flat priors, like least squares and `glm`.

For the two instrumental variables models of section 10.6 the reference is two-stage least squares with the adjusted standard error.

Not in the table: the models for which least squares or `glm` gives no reference. These are the models with weak priors for separated data in chapter 5 (section 5.8 and exercise 5.11), the negative binomial models of sections 6.2 and 8.3, the ordered logistic model of section 6.5, which recovers the known values of its simulated data, and the two earnings models of chapter 13. With four ethnic groups, `lmer` and MixedModels.jl estimate correlations of exactly -1 or 1 (a singular fit).

For the chapter 13 model with uranium as a county-level predictor, R's `lmer` stops early with its default optimizer (REML criterion 2132.2, no variation between the county intercepts). MixedModels.jl finds the better fit (2126.6), and so does `lmer` with `optimizer = "bobyqa"`.

All twelve notebooks run without an error. The numbers come from runs on 24 December 2026 with Julia 1.13.5 and CmdStan 2.40.0; the estimates of every model, and the script that produced them, are in [results/](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/README.md).
