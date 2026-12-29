# Results per chapter

How the projects compare, chapter by chapter:

* **R scripts**: the main differences between the least squares, `glm` and `lmer` estimates in the CmdStan notebooks and the output of the book's R scripts (R 4.3.3, arm 1.13-1). "–" means that the estimates agree; the text behind it says for which sections there is such output. They were not compared with the printed book page by page. [Open items per chapter](@ref) lists what is missing.
* **Stan vs R**: the number of Stan models compared and the largest |z| over their regression coefficients, where z = (Stan posterior mean − reference estimate) / standard error. The reference is the least squares, maximum likelihood or REML estimate of the same model.
* **DHMC vs Stan**: the number of DynamicHMC models compared and the largest |z| over all their parameters, where z = (mean − mean\_Stan) / sd\_Stan. A translation counts as done when |z| stays below about 0.1.
* **Turing vs Stan**: the same for the Turing.jl models of [ARMTuringPluto.jl](https://github.com/ARMModelingJulia/ARMTuringPluto.jl).
* **Time**: seconds for all fits of the chapter with each sampler. "–" means that there is no time for the chapter. The time of a fit is that of the slowest of its four chains, which run at the same time, warmup included. Compiling the models is not included.

| Chapter | R scripts: main differences | Stan vs R: models, max \|z\| | DHMC vs Stan: models, max \|z\| | Turing vs Stan: models, max \|z\| | DHMC (s) | Turing (s) | Stan (s) |
| :-- | :-- | :-: | :-: | :-: | --: | --: | --: |
| 2. Concepts and methods from basic probability and statistics | – (section 2.3; the rest is simulated) | – | – | – | – | – | – |
| 3. Linear regression: the basics | – | 5, 0.05 | 5, 0.08 | 5, 0.05 | 5.78 | 6.14 | 12.6 |
| 4. Linear regression: before and after fitting the model | – | 26, 0.03 | 27, 0.06 | 27, 0.06 | 8.91 | 38.0 | 4.4 |
| 5. Logistic regression | – | 14, 0.15 | 19, 0.07 | 19, 0.06 | 35.3 | 61.1 | 27.0 |
| 6. Generalized linear models | – (sections 6.2, 6.4, 6.7 and 6.8; 6.5 has simulated data) | 5, 0.08 | 6, 0.06 | 6, 0.05 | 7.62 | 8.0 | 13.6 |
| 7. Simulation of probability models and statistical inferences | – | 5, 0.08 | 4, 0.06 | 4, 0.07 | 5.82 | 6.62 | 14.3 |
| 8. Simulation for checking statistical procedures and model fits | – | 5, 0.04 | 5, 0.06 | 5, 0.05 | 1.27 | 1.74 | 1.1 |
| 9. Causal inference using regression on the treatment variable | – | 16, 0.05 | 16, 0.04 | 16, 0.05 | 0.645 | 1.65 | 0.531 |
| 10. Causal inference using more advanced models | – (sections 10.4 to 10.6; 10.3 has simulated data) | 11, 0.09 | 11, 0.08 | 11, 0.06 | 5.11 | 15.0 | 5.28 |
| 11. Multilevel structures | – (figure 11.5; no models) | – | – | – | – | – | – |
| 12. Multilevel linear models: the basics | – | 5, 0.12 | 5, 0.05 | 5, 0.05 | 7.63 | 7.15 | 3.06 |
| 13. Varying slopes, non-nested models, and other complexities | the model with uranium: `lmer` stops too early | 4, 0.08 | 6, 0.07 | 6, 0.09 | 112 | 139 | 104 |
| 14. Multilevel logistic regression | – (section 14.1) | 2, 0.14 | 2, 0.07 | 2, 0.06 | 110 | 104 | 153 |
| 16. Multilevel modeling in Bugs and R: the basics | – | 5, 0.05 | 10, 0.07 | 10, 0.08 | 37.7 | 31.1 | 17.8 |
| 17. Multilevel linear and generalized linear models in Bugs and R | – (sections 17.1 to 17.4; 17.5 and 17.6 have simulated data) | 10, 0.12 | 13, 0.14 | 13, 0.11 | 655 | 763 | 562 |
| 18. Likelihood and Bayesian inference and computation | – (sections 18.3 to 18.5; 18.7 has simulated data) | 4, 0.05 | 5, 0.07 | 5, 0.07 | 68.4 | 93.4 | 41.0 |
| 19. Debugging and speeding convergence | – (sections 19.3 to 19.5; the item response model has simulated data) | 4, 0.05 | 13, 0.10 | 13, 0.38 | 212 | 161 | 198 |
| 20. Sample size and power calculations | – (section 20.5) | 2, 0.02 | 2, 0.07 | 2, 0.06 | 65.9 | 20.9 | 9.16 |
| 21. Understanding and summarizing the fitted models | – (section 21.7; the other scripts need fitted models that are not in the scripts) | 5, 0.06 | 6, 0.07 | 6, 0.10 | 48.0 | 28.7 | 19.3 |
| 22. Analysis of variance | – | 1, 0.00 | 1, 0.04 | 1, 0.04 | 4.46 | 2.01 | 0.764 |
| 23. Causal inference using multilevel models | – (sections 23.1 and 23.4; 23.3 has simulated data) | 6, 0.12 | 6, 0.13 | 6, 0.09 | 165 | 48.5 | 52.0 |
| 24. Model checking and comparison | – (the logistic model) | 1, 0.12 | 4, 0.07 | 4, 0.08 | 14.5 | 15.7 | 11.1 |
| 25. Missing-data imputation | – (section 25.4) | 3, 0.21 | 3, 0.05 | 3, 0.04 | 1.71 | 6.13 | 1.32 |
| **Total** | | 139 | 169 | 169 | 1572 | 1558 | 1251 |

Chapters 2 and 11 have no Stan models, and chapter 15 has no R scripts, and so no notebook. All notebooks run without an error, with Stan, DynamicHMC.jl and Turing.jl.

**Stan vs R.** The larger differences come from the priors:

* **5** the models in the appendix with distance and arsenic have `normal(0, 1)` priors on the coefficients (up to 0.15). The other models of chapters 3 to 10 have flat priors, like least squares and `glm`.
* **12, 13** the first multilevel models have a `normal(0, 1)` prior on the mean intercept and the slope, where the book's Bugs models have nearly flat ones. The other models of these chapters, and those of chapter 16, have flat priors on the coefficients. The standard deviations of the models with varying slopes and of the non-nested models have half-normal priors, and so have the group effects of the later chapters with multilevel models.
* **13** for the model with uranium as a county-level predictor, R's `lmer` stops early with its default optimizer (REML criterion 2132.2, no variation between the county intercepts). MixedModels.jl finds the better fit (2126.6), and so does `lmer` with `optimizer = "bobyqa"`. With four ethnic groups, `lmer` and MixedModels.jl estimate correlations of exactly -1 or 1 (a singular fit).
* **25** the largest |z|, 0.21, is for the respondents over 65 in the model for positive earnings. Few of them have earnings, so the posterior distribution of the coefficient is skewed.

For the two instrumental variables models of section 10.6 and the two of section 23.4 the reference is two-stage least squares with the adjusted standard error. The models for which least squares or `glm` gives no reference are not counted:

* **5** the models with weak priors for separated data (section 5.8 and exercise 5.11);
* **6, 8** the negative binomial models (sections 6.2 and 8.3), and the ordered logistic model of section 6.5, which recovers the known values of its simulated data;
* **13** the two earnings models;
* **17** the Poisson, ordered and robit models (sections 17.5 to 17.7);
* **18, 19, 21** the social network model (section 18.7), the election, item response and eight schools models of chapter 19, and the eight schools model of section 21.8;
* **24** the models with a logarithmic link (section 24.2).

**DHMC vs Stan.** Of the 169 models, |z| stays below 0.1 for all parameters of 165 models. The other four are just above that line (up to 0.14), in chapters 17 and 23. Those are standard deviations and correlations with few effective draws, and in another run the largest differences are for other parameters or have the other sign, so this is Monte Carlo error. Not compared:

* **5** 13 of the 32 fits, which use the same program with other data or predictors;
* **8** the fake data of section 8.1: with five points the posterior has no finite variance;
* **16** the short runs that show how a sampler starts;
* **19** the pilots with redundant means, which do not converge in either sampler, and three schools with a uniform prior, whose posterior has very long tails.

**Turing vs Stan.** These are the same 169 models, with the same parameters except where the two notebooks parametrize a model differently. |z| stays below 0.1 for all parameters of 166 models. The other three are fits with few effective draws, and longer runs of both samplers bring the first two close to Stan:

* **17** the robit model, whose `sigma_region` has 0.11. With 2000 draws in each chain, instead of 1000, the largest |z| of this model is 0.05.
* **19** the radon model with a redundant mean, up to 0.38 for `sigma_eta`. It is in the book to show slow convergence, and it mixes slowly in both samplers. With 20,000 draws the largest |z| is 0.07.
* **19** the pilots with standard normal effects, 0.10 for `sigma_g`. In two other runs |z| stayed below 0.1.

Chapter 19 ran three times, and the table has the last run. In the first run the largest |z| was 0.42, for the pilots with parameter expansion, and it came from the run of Stan: with 80,000 draws in both samplers it is 0.01. The saved values of the other chapters are those of one run for each. The fits that are not compared are those of the list for DynamicHMC.jl above.

**Time.** The times are from a MacBook with an Apple A18 Pro and 8 GB of memory, on mains power, with macOS 27.4, Julia 1.13.1, CmdStan 2.40.0, DynamicHMC.jl 3.6.2 and Turing.jl 0.49.1. The Stan programs ran on 24 December 2026, DynamicHMC.jl on 24 December (chapter 3) and 25 December (the other chapters), and Turing.jl on 28 December. For each fit the four chains run at the same time, and its time is that of the slowest chain, warmup and sampling together, as the median over 3 to 5 seeds. The table adds up those medians over the fits of a chapter. Compiling a model is not included for any of them. In the Turing notebooks the chains run one after another, so a fit takes longer there than its time in the table.

* The totals are of the same order: 1572 seconds for DynamicHMC.jl, 1558 for Turing.jl and 1251 for Stan. A few slow models decide them. Stan is faster on most of the models with varying slopes (chapters 13, 17, 21 and 23), and DynamicHMC.jl on several multilevel logistic regressions with the election data (chapters 14, 17 and 19).
* The time says nothing about the number of effective draws. In effective draws per second, DynamicHMC.jl is ahead in 57 of the 183 fits that can be compared, and the median is 0.66 times that of Stan. It is less than half of Stan's in 82 fits, within a factor of two in 88, and more than twice Stan's in 13. The extremes are 0.14 (`fit_fake` in chapter 20) and 3.3 (`fit_light` in chapter 8).
* Turing.jl has a lower total than Stan in six chapters (3, 6, 7, 14, 19 and 23) and a higher one in the other fifteen. Two fits of chapter 17, `fit_latent` and `fit_robit`, take 538 of its 1558 seconds. The largest ratio to Stan is in chapter 4, with 38.0 seconds against 4.4.
* In effective draws per second, Turing.jl is ahead of Stan in 47 of the same 183 fits, and the median is 0.44 times that of Stan. It is less than half of Stan's in 100 fits, within a factor of two in 71, and more than twice Stan's in 12. The extremes are 0.043 (`partyid_fits_8` in chapter 4) and 3.8 (`fit_votes` in chapter 17). Compared with DynamicHMC.jl, Turing.jl is ahead in 53 fits, and the median is 0.81.
* Left out of these comparisons are five fits that did not converge: `quick` and `start` in chapter 16, which are too short on purpose, and `fit_redundant`, `fit_pilots_redundant` and `fit_pilots_expanded` in chapter 19.
* Many of the fits take less than 0.1 seconds, so small differences between those are noise.

The times and effective sample sizes of every fit are in [results/timings/table.md](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/timings/table.md), and [results/README.md](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/README.md) describes the scripts that make them.
