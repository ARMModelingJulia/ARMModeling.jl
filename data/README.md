# Datasets

The data of Gelman and Hill, *Data Analysis Using Regression and Multilevel/Hierarchical
Models* (2007), for the ARM notebook projects. Read them with `arm_datadir`:

```julia
using ARMModeling
kidiq = CSV.read(arm_datadir("KidIQ", "kidiq.csv"), DataFrame)
```

The files come from the [examples on the book's website](http://www.stat.columbia.edu/~gelman/arm/examples/).
"Chapters" are the chapters whose R scripts read the data.

## Converted by `scripts/convert_data.jl`

Comma separated; a missing value is an empty field; column names are in lower case, with `_`
for `.` (except in the `sis` file, where some names differ only in case).

| File | Contents | Original file | Chapters |
|---|---|---|---|
| `KidIQ/kid_iq.csv`, `KidIQ/kid_iq_ext_val.csv` | Test scores at age 3 and family background: data to fit, and data for external validation | `kid.iq.txt`, `kid.iq.ext.val.txt` | 3 |
| `mesquite/mesquite.csv` | Leaf weight and size of 46 mesquite bushes | `mesquite.dat` | 4 |
| `congress/congress.csv` | U.S. congressional elections by district, 1896-1992: state, district, incumbency, votes; -9 is not available | `cong3/*.asc` | 7 |
| `simulation/grades.csv` | Homework, midterm and final scores of 52 students | `gradesW4315.dat` | 8 |
| `lightspeed/lightspeed.csv` | Newcomb's 66 measurements of the speed of light, as deviations from 24,800 nanoseconds | `lightspeed.dat` | 8 |
| `roaches/roachdata.csv` | Roach counts in 262 apartments, before and after treatment | `roachdata.csv` | 6, 8 |
| `unemployment/unemployment.csv` | U.S. unemployment by year, from 1947 | `unemployment.dat` | 8 |
| `electric/electric.csv` | Electric Company experiment: test scores of 96 pairs of classes | `electric.dat` | 9, 23 |
| `ideology/ideo2.csv` | Ideology scores of members of Congress | `ideo2.dat` | 10 |
| `sesame/sesame.csv` | Sesame Street experiment, 240 children | `sesame.dta` | 10, 23 |
| `smoking/smoke_pub.csv` | Smoking of adolescents in repeated waves | `smoke_pub.dat` | 11 |
| `pilots/pilots.csv` | Flight simulator experiment: recovery by pilot group and scenario | `pilots.dat` | 13, 17, 19, 22 |
| `election88/polls.csv`, `election88/polls_subset.csv` | 1988 presidential election polls | `polls.dta`, `polls.subset.dat` | 14, 17, 19 |
| `election88/census88.csv` | Population by sex, race, age, education and state | `census88.dta` | 14 |
| `election88/presvote.csv` | Earlier presidential vote by state | `presvote.dta` | 14, 17 |
| `earnings/heightweight.csv` | Height (feet, inches) and weight of 2031 respondents; codes such as 9, 99 and 998 or 999 are not available | `wfw90.dat` | 18 |
| `schools/schools.csv` | Eight schools: estimated coaching effects and standard errors | `schools.dat` | 19 |
| `cd4/allvar.csv` | CD4 percentages of HIV-positive children over time | `allvar.csv` | 20 |
| `chicks/chickens.csv` | Chick brains exposed to electromagnetic fields, by frequency | `chickens.dat` | 21 |
| `dogs/dogs.csv` | Avoidance learning of 30 dogs in 25 trials: 1 is a shock, 0 an avoidance | `dogs.dat` | 24 |
| `sis/siswave3v4impute3.csv` | Social Indicators Survey of New York City families | `siswave3v4impute3.csv` | 25 |

## From RegressionAndOtherStories.jl

These files are used by the notebooks that started in
[RegressionAndOtherStoriesCmdStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl)
and keep the layout they had there: most have a first column with R's row names, and write a
missing value as `NA`. Read those with `missingstring = "NA"`.

| File | Contents | Chapters |
|---|---|---|
| `Death/polls.csv` | Opinions on the death penalty, by year | 2 |
| `KidIQ/kidiq.csv` | Test scores of 434 children, and their mothers' IQ and education | 3, 4 |
| `earnings/heights.csv` | Earnings and height of 2029 respondents | 4, 6, 7, 13 |
| `nes/nes.csv` | National Election Studies, 1952-2000: 34,908 of the 41,498 rows of the website's file, with recoded variables added | 4, 5 |
| `wells/wells.csv` | 3020 households with unsafe wells in Bangladesh | 5, 6, 7 |
| `radon/radon.csv` | 12,777 measurements of radon in U.S. houses (`srrs2.dat`) | 12, 13, 16-19, 21, 22 |
| `radon/cty.csv` | Uranium and location of U.S. counties | 12, 13, 16-18, 21 |

## Not available

Some scripts read data that is not on the website: police stops (`nypdstops2.csv`; chapters 2,
6, 17), storable votes (6, 17), birth weights (10), `candidate_effects.dat` (10, 14),
`election88.dta` (14), social networks (18), Advanced Placement scores (21) and Progresa (23).

## License

The [MIT License](../LICENSE.md) of this package covers its code, not these datasets. The
datasets remain under the terms of their original sources; the book names them. Check the
source before using the data elsewhere.
