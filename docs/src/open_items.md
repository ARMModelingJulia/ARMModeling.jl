# Open items per chapter

What the notebooks don't cover yet, and where they differ from the book. ARMCmdStanPluto.jl's [docs/Todo.md](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl/blob/main/docs/Todo.md) is the working list.

## Still to write

* **Chapter 2.** Weighted averages, and the interval for a ratio by simulation.
* **Chapter 13.** The Latin square data of figure 13.12.
* **Chapter 9.** Figures 9.10 and 9.11, which have no R script.
* **Chapter 10.** Figures 10.3 to 10.5, which need the birth weight data.
* **Chapter 15** has no notebook, because it has no R scripts and its data are not available.

## Differences from the book

* **Chapters 4 to 6.** Sections 4.3, 5.3, 6.3 and 6.6 have no R script. The notebooks have short examples of their own for 4.3 and 5.3, and skip 6.3 and 6.6.
* **Chapter 5.** The Stan models with distance and arsenic in the appendix have `normal(0, 1)` priors. The estimates are close to those of `glm`.
* **Chapter 5.** The models for separated data have `normal(0, 2.5)` priors, because with flat priors there is no finite estimate.
* **Chapter 6.** The data on police stops (section 6.2) and storable votes (section 6.5) are not available. The notebook fits the same models to the roach data of chapter 8 and to simulated votes.
* **Chapters 7 to 9.** Posterior draws take the place of the draws from R's `sim`.
* **Chapter 8.** The overdispersed model for the roach data is fitted in two ways: as in the R script, from the `quasipoisson` estimates, and with the overdispersion as a parameter in Stan. The estimates of the overdispersion differ (65 and about 85).
* **Chapter 10.** The birth weight data (section 10.3) are not available. The notebook shows propensity score matching with simulated data. In section 10.6, a Stan model for both equations takes the place of `tsls`.
* **Chapters 12 and 13.** Some Stan models have weak priors where the book's Bugs models have nearly flat ones. The estimates are close to those of `lmer`.
* **Chapter 13.** For the model with uranium, R's `lmer` stops early with its default optimizer, so its estimates differ from those of MixedModels.jl; see [Results per chapter](@ref).
* **Chapter 13.** Section 13.2 has formulas only, like its R script.
* **Chapter 14.** The files with the effects of the candidates' home states and the result of the 1988 election are not available, so the earlier votes are not corrected. The script's comment on the region codes has 2 and 3 the wrong way around: 2 is the north central region and 3 the south.
* **Chapter 16.** The models are written in Stan instead of Bugs. The script of section 16.5 uses a variable `winter` without defining it; the notebook defines it from the month of the measurement.
* **Chapter 17.** The data on police stops (17.5) and storable votes (17.6) are not available. The notebook simulates such data, and the models recover the known values.
* **Chapter 17.** The degrees of freedom of the robit model (17.7) are fixed at 4. Estimating them, as the Bugs model does, takes much longer, and the data say little about them. The Stan programs for the latent data leave out a line of the Bugs models that would count the data twice.
* **Chapter 18.** The Gibbs sampler with predictors draws the coefficients given the current standard deviations; the script draws them with `sim`, which also draws a new standard deviation. The social network data (18.7) are not available, so the notebook uses simulated data.
* **Chapter 19.** The book's methods speed up the Gibbs sampler of Bugs. The notebook compares them in Stan, where redundant parameters make the sampling slower. The scripts have no data for the item response model, so the notebook simulates them.
* **Chapter 20.** Only section 20.5 has an R script.
* **Chapter 21.** Most scripts have only the lines that summarize a fitted model. The notebook applies them to the radon and flight simulator models; the data on answers to the advanced placement test (21.3) are not available. The Bugs model of section 21.8 has no data, so the notebook uses the eight schools.
* **Chapter 23.** The data on the educational subsidy program (23.3) are not available. The notebook simulates such data.
* **Chapter 24.** The Bugs code for the full multilevel model gives only a part of the covariance matrix. The Stan model has two standard deviations and a correlation.
* **Chapter 25.** The regressions for imputation are fitted in Stan as well, which gives many random imputations instead of one.
* **Chapter 11.** The available smoking data have one predictor for the parents, instead of one for each parent.

Simulated examples use random numbers that differ from the book's, so only their conclusions carry over.
