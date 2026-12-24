# Results per chapter

How the notebooks of ARMCmdStanPluto.jl compare with the book's R scripts, chapter by chapter:

* **R scripts**: whether the least squares, `glm` and `lmer` estimates in the notebook agree with the output of the R scripts (R 4.3.3, arm 1.13-1). They were compared with that output, not with the printed book page by page.
* **Stan vs reference**: the number of Stan models compared and the largest |z| over their regression coefficients, where z = (Stan posterior mean − reference estimate) / standard error. The reference is the least squares, maximum likelihood or REML estimate of the same model.

| Chapter | R scripts | Stan vs reference: models, max \|z\| |
|:--|:--|:-:|
| 2. Concepts and methods from basic probability and statistics | agree (section 2.3; the rest is simulated) | – |
| 3. Linear regression: the basics | agree | 5, 0.05 |
| 4. Linear regression: before and after fitting the model | agree (section 4.1) | 1, 0.01 |
| 5. Logistic regression | agree (sections 5.1 and 5.4) | 4, 0.14 |
| 12. Multilevel linear models: the basics | agree | 4, 0.12 |
| 13. Varying slopes, non-nested models, and other complexities | agree, except the model with uranium | 1, 0.09 |
| **Total** | | 15 |

The other chapters have no notebook yet; [Open items per chapter](@ref) lists what is missing.

The larger differences come from the priors. In chapter 5, the models with distance and arsenic have `normal(0, 1)` priors on the coefficients, and the largest |z|, 0.14, belongs to one of them. The multilevel models of chapters 12 and 13 have a `normal(0, 1)` prior on the mean intercept and the slope, where the book's Bugs models have nearly flat ones. The chapter 3 and 4 models have flat priors, like least squares.

For the chapter 13 model with uranium as a county-level predictor, R's `lmer` stops early with its default optimizer (REML criterion 2132.2, no variation between the county intercepts). MixedModels.jl finds the better fit (2126.6), and so does `lmer` with `optimizer = "bobyqa"`.

All six notebooks run without an error. The numbers come from runs on 24 December 2026 with Julia 1.13.5 and CmdStan 2.40.0; the estimates of every model, and the script that produced them, are in [results/](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/README.md).
