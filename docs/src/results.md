# Results per chapter

How the notebooks of ARMCmdStanPluto.jl compare with the book's R scripts, chapter by chapter:

* **R scripts**: whether the least squares, `glm` and `lmer` estimates in the notebook agree with the output of the R scripts (R 4.3.3, arm 1.13-1). They were compared with that output, not with the printed book page by page.
* **Stan vs reference**: the number of Stan models compared and the largest |z| over their regression coefficients, where z = (Stan posterior mean − reference estimate) / standard error. The reference is the least squares, maximum likelihood or REML estimate of the same model.
* **Stan fits**, **Build**, **Run**: the number of times the notebook samples a Stan model, the time to build all its Stan programs, and the time to sample all the fits, warmup included. The run time of a fit is that of the slowest of its four chains, the median over three to five seeds.
* **ESS/s**: the effective sample size per second of the slowest and of the fastest fit. It leaves out two short runs of chapter 16 and three fits of chapter 19 with redundant parameters, which don't converge well.

The times are from a MacBook with an Apple A18 Pro; [Timings of the Stan models](@ref) has them for every fit.

| Chapter | R scripts | Stan vs reference: models, max \|z\| | Stan fits | Build (s) | Run (s) | ESS/s |
| :-- | :-- | :-: | --: | --: | --: | :-: |
| 2. Concepts and methods from basic probability and statistics | agree (section 2.3; the rest is simulated) | – | – | – | – | – |
| 3. Linear regression: the basics | agree | 5, 0.05 | 5 | 8 | 12.6 | 109 – 5488 |
| 4. Linear regression: before and after fitting the model | agree | 26, 0.03 | 27 | 10 | 4.4 | 1941 – 135080 |
| 5. Logistic regression | agree | 14, 0.15 | 32 | 21 | 27.0 | 431 – 12710 |
| 6. Generalized linear models | agree (sections 6.2, 6.4, 6.7 and 6.8; 6.5 has simulated data) | 5, 0.08 | 6 | 17 | 13.6 | 245 – 29897 |
| 7. Simulation of probability models and statistical inferences | agree | 5, 0.08 | 4 | 10 | 14.3 | 244 – 1089 |
| 8. Simulation for checking statistical procedures and model fits | agree | 5, 0.04 | 6 | 17 | 1.1 | 2806 – 106255 |
| 9. Causal inference using regression on the treatment variable | agree | 16, 0.05 | 16 | 5 | 0.531 | 85769 – 121057 |
| 10. Causal inference using more advanced models | agree (sections 10.4 to 10.6; 10.3 has simulated data) | 11, 0.09 | 11 | 13 | 5.28 | 388 – 135959 |
| 11. Multilevel structures | agree (figure 11.5; no models) | | – | – | – | – |
| 12. Multilevel linear models: the basics | agree | 5, 0.12 | 5 | 13 | 3.06 | 604 – 65282 |
| 13. Varying slopes, non-nested models, and other complexities | agree, except the model with uranium (see below) | 4, 0.08 | 6 | 19 | 104 | 19.3 – 3426 |
| 14. Multilevel logistic regression | agree (section 14.1) | 2, 0.14 | 2 | 10 | 153 | 6.67 – 261 |
| 16. Multilevel modeling in Bugs and R: the basics | agree | 5, 0.05 | 13 | 24 | 17.8 | 277 – 9923 |
| 17. Multilevel linear and generalized linear models in Bugs and R | agree (sections 17.1 to 17.4; 17.5 and 17.6 have simulated data) | 10, 0.12 | 13 | 54 | 562 | 3.8 – 1523 |
| 18. Likelihood and Bayesian inference and computation | agree (sections 18.3 to 18.5; 18.7 has simulated data) | 4, 0.05 | 5 | 17 | 41.0 | 80.2 – 3469 |
| 19. Debugging and speeding convergence | agree (sections 19.3 to 19.5; the item response model has simulated data) | 4, 0.05 | 15 | 44 | 198 | 5.97 – 11718 |
| 20. Sample size and power calculations | agree (section 20.5) | 2, 0.02 | 2 | 5 | 9.16 | 141 – 380 |
| 21. Understanding and summarizing the fitted models | agree (section 21.7; the other scripts need fitted models that are not in the scripts) | 5, 0.06 | 6 | 16 | 19.3 | 79.9 – 10482 |
| 22. Analysis of variance | agree | 1, 0.00 | 1 | 4 | 0.764 | 2002 |
| 23. Causal inference using multilevel models | agree (sections 23.1 and 23.4; 23.3 has simulated data) | 6, 0.12 | 6 | 29 | 52.0 | 54.5 – 790 |
| 24. Model checking and comparison | agree (the logistic model) | 1, 0.12 | 4 | 15 | 11.1 | 142 – 2688 |
| 25. Missing-data imputation | agree (section 25.4) | 3, 0.21 | 3 | 10 | 1.32 | 14613 – 17307 |
| **Total** | | 139 | 188 | 361 | 1251 | 3.8 – 135959 |

Chapter 15 has no R scripts, and so no notebook. [Open items per chapter](@ref) lists what is missing in the others.

The larger differences come from the priors. In chapter 5, the models in the appendix with distance and arsenic have `normal(0, 1)` priors on the coefficients, and |z| is up to 0.15. The largest |z|, 0.21, is in chapter 25, for the respondents over 65 in the model for positive earnings: few of them have earnings, so the posterior distribution of the coefficient is skewed. The first multilevel models of chapters 12 and 13 have a `normal(0, 1)` prior on the mean intercept and the slope, where the book's Bugs models have nearly flat ones. The other models of chapters 12 and 13, and those of chapter 16, have flat priors on the coefficients; the standard deviations of the models with varying slopes and of the non-nested models have half-normal priors, and so have the group effects of the later chapters with multilevel models. The other models of chapters 3 to 10 have flat priors, like least squares and `glm`.

For the two instrumental variables models of section 10.6 and the two of section 23.4 the reference is two-stage least squares with the adjusted standard error.

Not in the table: the models for which least squares or `glm` gives no reference. These are the models with weak priors for separated data in chapter 5 (section 5.8 and exercise 5.11), the negative binomial models of sections 6.2 and 8.3, the ordered logistic model of section 6.5, which recovers the known values of its simulated data, the Poisson, ordered and robit models of sections 17.5 to 17.7, the social network model of section 18.7, the election, item response and eight schools models of chapter 19, the eight schools model of section 21.8, the models with a logarithmic link of section 24.2, and the two earnings models of chapter 13. With four ethnic groups, `lmer` and MixedModels.jl estimate correlations of exactly -1 or 1 (a singular fit).

For the chapter 13 model with uranium as a county-level predictor, R's `lmer` stops early with its default optimizer (REML criterion 2132.2, no variation between the county intercepts). MixedModels.jl finds the better fit (2126.6), and so does `lmer` with `optimizer = "bobyqa"`.

All twenty-three notebooks run without an error. The numbers come from runs on 24 December 2026 with Julia 1.13.5 and CmdStan 2.40.0; the estimates of every model, and the script that produced them, are in [results/](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/README.md).
