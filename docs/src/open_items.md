# Open items per chapter

What the notebooks don't cover yet, and where they differ from the book. ARMCmdStanPluto.jl's [docs/Todo.md](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl/blob/main/docs/Todo.md) is the working list.

## Still to write

* **Chapter 2.** Weighted averages, and the interval for a ratio by simulation.
* **Chapter 12.** Figures 12.5 and 12.6, and sections 12.6 and 12.8.
* **Chapter 13.** Figures 13.1 and 13.2, the Stan versions of the models with varying slopes, and sections 13.4 and 13.5.
* **Chapter 9.** Figures 9.10 and 9.11, which have no R script.
* **Chapter 10.** Figures 10.3 to 10.5, which need the birth weight data.
* **Chapters 11, 14 and 16 to 25** have no notebook yet.

## Differences from the book

* **Chapters 4 to 6.** Sections 4.3, 5.3, 6.3 and 6.6 have no R script. The notebooks have short examples of their own for 4.3 and 5.3, and skip 6.3 and 6.6.
* **Chapter 5.** The Stan models with distance and arsenic in the appendix have `normal(0, 1)` priors. The estimates are close to those of `glm`.
* **Chapter 5.** The models for separated data have `normal(0, 2.5)` priors, because with flat priors there is no finite estimate.
* **Chapter 6.** The data on police stops (section 6.2) and storable votes (section 6.5) are not available. The notebook fits the same models to the roach data of chapter 8 and to simulated votes.
* **Chapters 7 to 9.** Posterior draws take the place of the draws from R's `sim`.
* **Chapter 8.** The overdispersed model for the roach data is fitted in two ways: as in the R script, from the `quasipoisson` estimates, and with the overdispersion as a parameter in Stan. The estimates of the overdispersion differ (65 and about 85).
* **Chapter 10.** The birth weight data (section 10.3) are not available. The notebook shows propensity score matching with simulated data. In section 10.6, a Stan model for both equations takes the place of `tsls`.
* **Chapters 12 and 13.** The Stan models have weak priors where the book's Bugs models have nearly flat ones. The estimates are close to those of `lmer`.
* **Chapter 13.** For the model with uranium, R's `lmer` stops early with its default optimizer, so its estimates differ from those of MixedModels.jl; see [Results per chapter](@ref).

Simulated examples use random numbers that differ from the book's, so only their conclusions carry over.
