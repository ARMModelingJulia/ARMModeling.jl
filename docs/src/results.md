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
| 11. Multilevel structures | agree (figure 11.5; no models) | |
| 12. Multilevel linear models: the basics | agree | 5, 0.12 |
| 13. Varying slopes, non-nested models, and other complexities | agree, except the model with uranium (see below) | 4, 0.08 |
| 14. Multilevel logistic regression | agree (section 14.1) | 2, 0.14 |
| 16. Multilevel modeling in Bugs and R: the basics | agree | 5, 0.05 |
| 17. Multilevel linear and generalized linear models in Bugs and R | agree (sections 17.1 to 17.4; 17.5 and 17.6 have simulated data) | 10, 0.12 |
| 18. Likelihood and Bayesian inference and computation | agree (sections 18.3 to 18.5; 18.7 has simulated data) | 4, 0.05 |
| 19. Debugging and speeding convergence | agree (sections 19.3 to 19.5; the item response model has simulated data) | 4, 0.05 |
| 20. Sample size and power calculations | agree (section 20.5) | 2, 0.02 |
| 21. Understanding and summarizing the fitted models | agree (section 21.7; the other scripts need fitted models that are not in the scripts) | 5, 0.06 |
| 22. Analysis of variance | agree | 1, 0.00 |
| 23. Causal inference using multilevel models | agree (sections 23.1 and 23.4; 23.3 has simulated data) | 6, 0.12 |
| 24. Model checking and comparison | agree (the logistic model) | 1, 0.12 |
| 25. Missing-data imputation | agree (section 25.4) | 3, 0.21 |
| **Total** | | 139 |

The other chapters have no notebook yet; [Open items per chapter](@ref) lists what is missing.

The larger differences come from the priors. In chapter 5, the models in the appendix with distance and arsenic have `normal(0, 1)` priors on the coefficients, and |z| is up to 0.15. The largest |z|, 0.21, is in chapter 25, for the respondents over 65 in the model for positive earnings: few of them have earnings, so the posterior distribution of the coefficient is skewed. The first multilevel models of chapters 12 and 13 have a `normal(0, 1)` prior on the mean intercept and the slope, where the book's Bugs models have nearly flat ones. The other models of chapters 12 and 13, and those of chapter 16, have flat priors on the coefficients; the standard deviations of the models with varying slopes and of the non-nested models have half-normal priors, and so have the group effects of the later chapters with multilevel models. The other models of chapters 3 to 10 have flat priors, like least squares and `glm`.

For the two instrumental variables models of section 10.6 and the two of section 23.4 the reference is two-stage least squares with the adjusted standard error.

Not in the table: the models for which least squares or `glm` gives no reference. These are the models with weak priors for separated data in chapter 5 (section 5.8 and exercise 5.11), the negative binomial models of sections 6.2 and 8.3, the ordered logistic model of section 6.5, which recovers the known values of its simulated data, the Poisson, ordered and robit models of sections 17.5 to 17.7, the social network model of section 18.7, the election, item response and eight schools models of chapter 19, the eight schools model of section 21.8, the models with a logarithmic link of section 24.2, and the two earnings models of chapter 13. With four ethnic groups, `lmer` and MixedModels.jl estimate correlations of exactly -1 or 1 (a singular fit).

For the chapter 13 model with uranium as a county-level predictor, R's `lmer` stops early with its default optimizer (REML criterion 2132.2, no variation between the county intercepts). MixedModels.jl finds the better fit (2126.6), and so does `lmer` with `optimizer = "bobyqa"`.

All twenty-three notebooks run without an error. The numbers come from runs on 24 December 2026 with Julia 1.13.5 and CmdStan 2.40.0; the estimates of every model, and the script that produced them, are in [results/](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/README.md).
