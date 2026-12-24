# Open items per chapter

What the notebooks don't cover yet, and where they differ from the book. ARMCmdStanPluto.jl's [docs/Todo.md](https://github.com/ARMModelingJulia/ARMCmdStanPluto.jl/blob/main/docs/Todo.md) is the working list.

## Still to write

* **Chapter 2.** Weighted averages, and the interval for a ratio by simulation.
* **Chapter 4.** Sections 4.2 to 4.7.
* **Chapter 5.** Figures 5.8 to 5.11, and sections 5.5 to 5.8. Section 5.3 is only a heading.
* **Chapter 12.** Figures 12.5 and 12.6, and sections 12.6 and 12.8.
* **Chapter 13.** Figures 13.1 and 13.2, the Stan versions of the models with varying slopes, and sections 13.4 and 13.5.
* **Chapters 6 to 11, 14 and 16 to 25** have no notebook yet.

## Differences from the book

* **Chapter 5.** The Stan models with distance and arsenic have `normal(0, 1)` priors. The estimates are close to those of `glm`.
* **Chapters 12 and 13.** The Stan models have weak priors where the book's Bugs models have nearly flat ones. The estimates are close to those of `lmer`.
* **Chapter 13.** For the model with uranium, R's `lmer` stops early with its default optimizer, so its estimates differ from those of MixedModels.jl; see [Results per chapter](@ref).

Simulated examples use random numbers that differ from the book's, so only their conclusions carry over.
