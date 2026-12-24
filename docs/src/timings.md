# Timings of the Stan models

How long CmdStan takes to sample the models of the ARMCmdStanPluto.jl notebooks, as a baseline to compare other samplers with.

## Machine and settings

* MacBook with an Apple A18 Pro (2 performance and 4 efficiency cores) and 8 GB of memory, on mains power; macOS 27.4.
* CmdStan 2.40.0, built with Apple clang 21.0.0 and `STAN_THREADS`; CmdStan.jl 7.0.3; Julia 1.13.1.
* Four chains in one CmdStan process with four threads, each with 1000 warmup and 1000 sampling iterations, unless `summary.csv` gives other numbers. With only two performance cores, some chains run on slower cores than others.
* The models ran one after another, on 24 December 2026, with the notebooks of commit `609d159` of ARMCmdStanPluto.jl. Each fit ran with the seeds 1 to 5, or 1 to 3 if it took more than 2 seconds.

## What the columns mean

The times, the effective sample sizes and ESS/s are medians over the seeds. Each program was built once.

* **Build**: the time to translate and compile the Stan program. It is not part of the other times. CmdStan.jl keeps the executables, so a notebook builds a program only once; fits of the same program show the same build time.
* **Warmup** and **Sampling**: the time of the slowest chain, as CmdStan reports it. Reading the data and starting the process are not included.
* **Min. ESS**: the smallest bulk effective sample size over the variables in the `parameters` block, for the four chains together.
* **ESS/s**: the smallest effective sample size divided by the time of the slowest chain, warmup and sampling together.
* **ESS/s, range**: the lowest and highest value over the seeds.
* **R\_hat** and **Divergent**: the largest R\_hat of a parameter and the largest number of divergent transitions over the seeds. An ESS/s with a high R\_hat is not reliable.

## Which fits to compare

* The names are those of the variables in the notebooks. A number at the end (`fit_yr_2`) counts the repeats of the same line, for example the years in a loop. `summary.csv` has the line numbers.
* In chapter 16, `quick` (10 iterations) and `start` (300 iterations) show how a sampler starts. They are not meant to converge.
* In chapter 19, `fit_redundant` and `fit_pilots_redundant` have parameters that the data don't determine, so their R\_hat is about 3 and their ESS/s says nothing about the speed. `fit_pilots_expanded` has the same problem to a lesser degree.
* Many models take less than 0.1 seconds. CmdStan reports milliseconds, so small differences between those are noise. For the speed of the sampler itself, `summary.csv` also has the time of a leapfrog step.

## DynamicHMC

The last three columns are for the same models with DynamicHMC.jl, from the notebooks of [ARMDHMCPluto.jl](https://github.com/ARMModelingJulia/ARMDHMCPluto.jl). A dash means that the chapter has not been translated or timed yet.

* **DHMC (s)**: the time of the slowest chain, warmup and sampling together. Compare it with the sum of **Warmup** and **Sampling**.
* **DHMC min. ESS** and **DHMC ESS/s**: as for Stan.

The settings are as close to those of CmdStan as the two samplers allow: the same machine, four chains at the same time in four threads, 1000 draws in each chain, and the same number of seeds. The warmup of DynamicHMC.jl has 900 iterations after the search for the first step size, against 1000 for Stan. Compiling the model is not included for either of them.

The timings of every run, the tail ESS, the numbers of leapfrog steps and the scripts are in [results/timings/](https://github.com/ARMModelingJulia/ARMModeling.jl/blob/main/results/timings/README.md).

## Results

| Ch. | Fit | Build (s) | Warmup (s) | Sampling (s) | Min. ESS | ESS/s | ESS/s, range | R_hat | Divergent |
|:--|:--|--:|--:|--:|--:|--:|:-:|--:|--:|
| 3 | `fit_hs` | 2.3 | 0.181 | 0.131 | 1663 | 5488 | 3224 – 6345 | 1.004 | 0 |
| 3 | `fit_iq` | 2.3 | 0.519 | 0.337 | 1257 | 1519 | 1367 – 1799 | 1.005 | 0 |
| 3 | `fit_hs_iq` | 2.6 | 1.39 | 0.828 | 1556 | 730 | 673 – 755 | 1.003 | 0 |
| 3 | `fit_inter` | 3.2 | 3.97 | 3.43 | 788 | 109 | 79.7 – 125 | 1.006 | 0 |
| 3 | `fit_all` | 2.6 | 1.32 | 0.799 | 1595 | 749 | 583 – 774 | 1.005 | 0 |
| 4 | `earnings_fit` | 3.7 | 2.0 | 0.191 | 4114 | 1941 | 1762 – 2109 | 1.002 | 0 |
| 4 | `earnings_s_fit` | 2.3 | 0.161 | 0.182 | 3560 | 10347 | 8581 – 11512 | 1.002 | 0 |
| 4 | `fit_kid` | 4.1 | 0.036 | 0.03 | 4633 | 75237 | 66832 – 79681 | 1.003 | 0 |
| 4 | `fit_kid_c` | 4.1 | 0.038 | 0.029 | 4606 | 75496 | 60658 – 81872 | 1.003 | 0 |
| 4 | `fit_kid_c2` | 4.1 | 0.038 | 0.031 | 4703 | 69387 | 63612 – 73840 | 1.002 | 0 |
| 4 | `fit_kid_z` | 4.1 | 0.038 | 0.03 | 4574 | 66661 | 63268 – 73125 | 1.003 | 0 |
| 4 | `fit_log1` | 4.1 | 0.022 | 0.029 | 3724 | 75896 | 71612 – 92515 | 1.004 | 0 |
| 4 | `fit_log10` | 4.1 | 0.02 | 0.028 | 3757 | 78273 | 68742 – 90365 | 1.004 | 0 |
| 4 | `fit_log2` | 4.1 | 0.026 | 0.036 | 4045 | 65238 | 63109 – 70169 | 1.002 | 0 |
| 4 | `fit_log3` | 4.1 | 0.033 | 0.046 | 4742 | 61864 | 60420 – 65120 | 1.002 | 0 |
| 4 | `fit_log4` | 4.1 | 0.034 | 0.044 | 4713 | 60419 | 56156 – 63445 | 1.002 | 0 |
| 4 | `fit_log5` | 4.1 | 0.027 | 0.038 | 4436 | 70415 | 64577 – 77005 | 1.003 | 0 |
| 4 | `fit_work` | 4.1 | 0.039 | 0.03 | 4521 | 65644 | 64207 – 70677 | 1.004 | 0 |
| 4 | `fit_mes1` | 4.1 | 0.134 | 0.029 | 4500 | 27977 | 22973 – 31888 | 1.004 | 0 |
| 4 | `fit_mes2` | 4.1 | 0.014 | 0.028 | 4359 | 109124 | 106397 – 117221 | 1.004 | 0 |
| 4 | `fit_mes3` | 4.1 | 0.01 | 0.016 | 3292 | 135080 | 121636 – 155362 | 1.005 | 0 |
| 4 | `fit_mes4` | 4.1 | 0.013 | 0.028 | 4761 | 120511 | 106969 – 131519 | 1.004 | 0 |
| 4 | `fit_mes5` | 4.1 | 0.012 | 0.022 | 3708 | 115652 | 111841 – 131483 | 1.003 | 0 |
| 4 | `fit_mes6` | 4.1 | 0.013 | 0.027 | 4195 | 113368 | 102702 – 140854 | 1.004 | 0 |
| 4 | `partyid_fits` | 4.1 | 0.049 | 0.065 | 6780 | 60955 | 58809 – 62237 | 1.004 | 0 |
| 4 | `partyid_fits_2` | 4.1 | 0.056 | 0.073 | 6854 | 55273 | 49709 – 59121 | 1.007 | 0 |
| 4 | `partyid_fits_3` | 4.1 | 0.056 | 0.074 | 6999 | 55546 | 52806 – 59729 | 1.004 | 0 |
| 4 | `partyid_fits_4` | 4.1 | 0.052 | 0.068 | 6947 | 58870 | 53191 – 62753 | 1.005 | 0 |
| 4 | `partyid_fits_5` | 4.1 | 0.036 | 0.054 | 6787 | 80162 | 62270 – 88659 | 1.005 | 0 |
| 4 | `partyid_fits_6` | 4.1 | 0.056 | 0.077 | 7318 | 56654 | 48273 – 60129 | 1.003 | 0 |
| 4 | `partyid_fits_7` | 4.1 | 0.027 | 0.047 | 6729 | 94768 | 86740 – 110913 | 1.005 | 0 |
| 4 | `partyid_fits_8` | 4.1 | 0.054 | 0.072 | 6736 | 55214 | 48784 – 64060 | 1.005 | 0 |
| 5 | `nes_fit` | 3.5 | 0.43 | 0.447 | 808 | 922 | 830 – 1114 | 1.011 | 0 |
| 5 | `fit_yr` | 3.5 | 0.384 | 0.393 | 697 | 937 | 649 – 1005 | 1.010 | 0 |
| 5 | `fit_yr_2` | 3.5 | 0.41 | 0.401 | 855 | 1029 | 841 – 1268 | 1.004 | 0 |
| 5 | `fit_yr_3` | 3.5 | 0.32 | 0.32 | 767 | 1257 | 1104 – 1489 | 1.006 | 0 |
| 5 | `fit_yr_4` | 3.5 | 0.383 | 0.395 | 855 | 1142 | 920 – 1175 | 1.008 | 0 |
| 5 | `fit_yr_5` | 3.5 | 0.307 | 0.311 | 738 | 1194 | 961 – 1377 | 1.010 | 0 |
| 5 | `fit_yr_6` | 3.5 | 0.561 | 0.59 | 743 | 675 | 519 – 781 | 1.015 | 0 |
| 5 | `fit_yr_7` | 3.5 | 0.452 | 0.45 | 786 | 898 | 873 – 923 | 1.007 | 0 |
| 5 | `fit_yr_8` | 3.5 | 0.267 | 0.268 | 794 | 1498 | 1176 – 1670 | 1.010 | 0 |
| 5 | `fit_yr_9` | 3.5 | 0.444 | 0.459 | 813 | 919 | 824 – 1019 | 1.005 | 0 |
| 5 | `fit_yr_10` | 3.5 | 0.413 | 0.419 | 817 | 1002 | 883 – 1053 | 1.014 | 0 |
| 5 | `fit_yr_11` | 3.5 | 0.473 | 0.497 | 808 | 845 | 681 – 993 | 1.011 | 0 |
| 5 | `fit_yr_12` | 3.5 | 0.354 | 0.392 | 816 | 1112 | 820 – 1254 | 1.012 | 0 |
| 5 | `fit_yr_13` | 3.5 | 0.315 | 0.337 | 702 | 1111 | 1013 – 1529 | 1.011 | 0 |
| 5 | `wells_01_fit` | 3.6 | 0.754 | 0.343 | 818 | 787 | 657 – 824 | 1.007 | 0 |
| 5 | `fit_d100` | 4.7 | 0.16 | 0.181 | 3367 | 10348 | 9193 – 10634 | 1.002 | 0 |
| 5 | `fit_d100_as` | 4.7 | 0.198 | 0.221 | 3452 | 8398 | 7915 – 9497 | 1.002 | 0 |
| 5 | `fit_inter` | 4.7 | 0.23 | 0.261 | 3922 | 7939 | 7441 – 8673 | 1.002 | 0 |
| 5 | `fit_inter_c` | 4.7 | 0.23 | 0.259 | 4072 | 8096 | 7588 – 8648 | 1.002 | 0 |
| 5 | `fit_assoc` | 4.7 | 0.264 | 0.304 | 4915 | 8651 | 8129 – 8923 | 1.006 | 0 |
| 5 | `fit_educ` | 4.7 | 0.24 | 0.274 | 4330 | 8523 | 7844 – 9032 | 1.003 | 0 |
| 5 | `fit_educ_inter` | 4.7 | 0.283 | 0.315 | 5040 | 8499 | 8084 – 9453 | 1.004 | 0 |
| 5 | `fit_log_as` | 4.7 | 0.286 | 0.33 | 5453 | 8925 | 7974 – 9931 | 1.003 | 0 |
| 5 | `fit_avg` | 4.7 | 0.235 | 0.264 | 3809 | 7971 | 7753 – 8212 | 1.003 | 0 |
| 5 | `fit_avg_inter` | 4.7 | 0.244 | 0.274 | 4528 | 8707 | 7877 – 9348 | 1.003 | 0 |
| 5 | `fit_sep` | 3.3 | 0.027 | 0.03 | 737 | 12710 | 9834 – 14686 | 1.009 | 0 |
| 5 | `black_fits` | 3.3 | 0.219 | 0.203 | 1768 | 4109 | 3586 – 4720 | 1.004 | 0 |
| 5 | `black_fits_2` | 3.3 | 0.35 | 0.344 | 1897 | 2743 | 2254 – 2934 | 1.003 | 0 |
| 5 | `black_fits_3` | 3.3 | 0.229 | 0.225 | 1589 | 3504 | 3401 – 4126 | 1.003 | 0 |
| 5 | `black_fits_4` | 3.3 | 0.299 | 0.253 | 1698 | 3173 | 2465 – 3556 | 1.005 | 0 |
| 5 | `wells_a_fit` | 2.8 | 0.857 | 3.18 | 1938 | 488 | 356 – 513 | 1.005 | 0 |
| 5 | `wells_la_fit` | 3.5 | 0.691 | 3.03 | 1753 | 431 | 417 – 477 | 1.003 | 0 |
| 6 | `fit_pois` | 5.5 | 0.053 | 0.057 | 3348 | 29897 | 27892 – 34596 | 1.003 | 0 |
| 6 | `fit_nb` | 4.5 | 0.13 | 0.148 | 4643 | 16700 | 14573 – 18224 | 1.002 | 0 |
| 6 | `fit_probit` | 1.4 | 1.0 | 1.04 | 1270 | 627 | 572 – 632 | 1.007 | 0 |
| 6 | `fit_votes` | 2.4 | 0.088 | 0.075 | 2449 | 15601 | 14075 – 16976 | 1.003 | 0 |
| 6 | `fit_mixed` | 1.7 | 5.37 | 4.28 | 2290 | 245 | 226 – 254 | 1.002 | 0 |
| 6 | `fit_logit` | 1.8 | 0.709 | 0.756 | 1207 | 849 | 723 – 904 | 1.005 | 0 |
| 7 | `fit_earn` | 3.8 | 1.16 | 1.17 | 1924 | 833 | 791 – 1012 | 1.003 | 0 |
| 7 | `fit_vote` | 1.9 | 0.339 | 0.636 | 1060 | 1089 | 928 – 1347 | 1.009 | 0 |
| 7 | `fit_switch` | 2.4 | 0.705 | 0.746 | 1216 | 866 | 796 – 873 | 1.010 | 0 |
| 7 | `fit_compound` | 1.8 | 5.43 | 4.29 | 2290 | 244 | 228 – 251 | 1.002 | 0 |
| 8 | `fit_fake` | 4.8 | 0.015 | 0.021 | 441 | 12982 | 10779 – 15206 | 1.013 | 1 |
| 8 | `fit_grades` | 4.8 | 0.017 | 0.018 | 3526 | 106255 | 99639 – 110177 | 1.002 | 0 |
| 8 | `fit_light` | 1.6 | 0.01 | 0.056 | 3233 | 48991 | 41674 – 52079 | 1.003 | 0 |
| 8 | `fit_pois` | 4.2 | 0.05 | 0.057 | 3348 | 31890 | 29233 – 34932 | 1.003 | 0 |
| 8 | `fit_over` | 4.3 | 0.386 | 0.415 | 2269 | 2806 | 2498 – 2979 | 1.004 | 0 |
| 8 | `fit_ar` | 1.8 | 0.015 | 0.062 | 3587 | 48362 | 41314 – 50515 | 1.002 | 0 |
| 9 | `treat_fits` | 5.2 | 0.013 | 0.016 | 3222 | 107008 | 103940 – 125898 | 1.003 | 0 |
| 9 | `treat_fits_2` | 5.2 | 0.016 | 0.016 | 3608 | 120069 | 99266 – 123814 | 1.003 | 0 |
| 9 | `treat_fits_3` | 5.2 | 0.016 | 0.016 | 3288 | 106063 | 99041 – 124274 | 1.003 | 0 |
| 9 | `treat_fits_4` | 5.2 | 0.014 | 0.017 | 3207 | 114528 | 105111 – 117745 | 1.004 | 0 |
| 9 | `pre_fits` | 5.2 | 0.015 | 0.021 | 3816 | 112466 | 101229 – 123108 | 1.003 | 0 |
| 9 | `pre_fits_2` | 5.2 | 0.015 | 0.019 | 3886 | 117765 | 112899 – 124487 | 1.003 | 0 |
| 9 | `pre_fits_3` | 5.2 | 0.016 | 0.021 | 3492 | 101752 | 86542 – 116345 | 1.007 | 0 |
| 9 | `pre_fits_4` | 5.2 | 0.014 | 0.019 | 3862 | 113581 | 88960 – 135980 | 1.004 | 0 |
| 9 | `inter_fits` | 5.2 | 0.015 | 0.021 | 3908 | 111659 | 102474 – 115360 | 1.003 | 0 |
| 9 | `inter_fits_2` | 5.2 | 0.016 | 0.022 | 4309 | 119693 | 108411 – 125127 | 1.002 | 0 |
| 9 | `inter_fits_3` | 5.2 | 0.017 | 0.022 | 3992 | 105053 | 94026 – 109708 | 1.003 | 0 |
| 9 | `inter_fits_4` | 5.2 | 0.014 | 0.021 | 4193 | 121057 | 119411 – 145765 | 1.003 | 0 |
| 9 | `supp_fits` | 5.2 | 0.014 | 0.019 | 2978 | 90415 | 81344 – 99337 | 1.004 | 0 |
| 9 | `supp_fits_2` | 5.2 | 0.016 | 0.02 | 3566 | 106963 | 99582 – 113225 | 1.004 | 0 |
| 9 | `supp_fits_3` | 5.2 | 0.017 | 0.02 | 3002 | 85769 | 76770 – 92498 | 1.005 | 0 |
| 9 | `supp_fits_4` | 5.2 | 0.014 | 0.02 | 3076 | 92717 | 89576 – 96112 | 1.007 | 0 |
| 10 | `fit_ps` | 4.3 | 0.082 | 0.089 | 2516 | 15344 | 7970 – 15834 | 1.003 | 0 |
| 10 | `fit_all` | 4.8 | 0.047 | 0.038 | 4764 | 54367 | 53526 – 65367 | 1.004 | 0 |
| 10 | `fit_matched` | 4.8 | 0.029 | 0.029 | 4569 | 80002 | 76152 – 81788 | 1.003 | 0 |
| 10 | `fit_rd_near` | 4.8 | 0.013 | 0.021 | 3905 | 126587 | 87241 – 132240 | 1.004 | 0 |
| 10 | `fit_rd_all` | 4.8 | 0.015 | 0.024 | 3959 | 101508 | 90227 – 114151 | 1.003 | 0 |
| 10 | `fit_rd_inter` | 4.8 | 0.018 | 0.027 | 4369 | 100358 | 98961 – 105057 | 1.003 | 0 |
| 10 | `fit_rd_z` | 4.8 | 0.016 | 0.029 | 4837 | 112787 | 107595 – 116718 | 1.003 | 0 |
| 10 | `fit_watched` | 4.8 | 0.011 | 0.017 | 3694 | 135959 | 124681 – 143600 | 1.002 | 0 |
| 10 | `fit_score` | 4.8 | 0.018 | 0.018 | 3599 | 101953 | 98217 – 118749 | 1.003 | 0 |
| 10 | `fit_iv_simple` | 4.0 | 1.1 | 0.875 | 1401 | 737 | 682 – 778 | 1.004 | 0 |
| 10 | `fit_iv_adjusted` | 4.0 | 1.75 | 1.15 | 1099 | 388 | 360 – 414 | 1.004 | 0 |
| 12 | `partial_pooling_no_predictor_fit` | 3.7 | 0.214 | 0.252 | 1090 | 2396 | 2060 – 2573 | 1.013 | 0 |
| 12 | `complete_pooling_one_predictor_fit` | 2.6 | 0.019 | 0.026 | 2889 | 65282 | 62800 – 76828 | 1.005 | 0 |
| 12 | `partial_pooling_one_predictor_fit` | 2.6 | 0.198 | 0.241 | 1490 | 3356 | 2707 – 3645 | 1.009 | 0 |
| 12 | `y_x_fit` | 1.8 | 0.136 | 0.161 | 2800 | 9396 | 8783 – 9951 | 1.002 | 0 |
| 12 | `fit_u` | 2.4 | 1.16 | 0.643 | 1030 | 604 | 436 – 667 | 1.009 | 0 |
| 13 | `m0_fit` | 4.2 | 0.197 | 0.24 | 1490 | 3426 | 2701 – 3663 | 1.009 | 0 |
| 13 | `fit_m3` | 5.5 | 1.91 | 1.56 | 566 | 164 | 160 – 166 | 1.009 | 2 |
| 13 | `fit_m4` | 5.5 | 2.04 | 1.64 | 941 | 259 | 241 – 314 | 1.006 | 0 |
| 13 | `fit_earn` | 5.5 | 7.13 | 5.72 | 1073 | 78.9 | 78.0 – 83.3 | 1.004 | 2 |
| 13 | `fit_pilots` | 3.5 | 0.305 | 0.312 | 917 | 1387 | 1234 – 1598 | 1.010 | 0 |
| 13 | `fit_earn_age` | 6.3 | 46.0 | 33.3 | 1585 | 19.3 | 14.1 – 21.6 | 1.008 | 0 |
| 14 | `fit_m1` | 4.2 | 3.16 | 2.37 | 1461 | 261 | 250 – 280 | 1.006 | 0 |
| 14 | `fit_m2` | 5.9 | 69.8 | 79.5 | 994 | 6.67 | 6.31 – 7.24 | 1.007 | 0 |
| 16 | `quick` | 3.5 | 0.014 | 0.01 | 20 | 870 | 833 – 909 | 2.563 | 10 |
| 16 | `fit_1` | 3.5 | 0.494 | 0.526 | 1459 | 1416 | 1284 – 1699 | 1.006 | 0 |
| 16 | `start` | 3.5 | 0.21 | 0.159 | 520 | 1468 | 1137 – 1672 | 1.025 | 0 |
| 16 | `fit_pooled` | 2.7 | 0.139 | 0.153 | 2824 | 9923 | 9287 – 10544 | 1.003 | 0 |
| 16 | `fit_unpooled` | 2.0 | 0.516 | 0.451 | 3552 | 3782 | 3444 – 4299 | 1.006 | 0 |
| 16 | `fit_winter` | 1.9 | 0.362 | 0.395 | 1622 | 2249 | 2036 – 2403 | 1.004 | 0 |
| 16 | `fit_2` | 2.6 | 1.18 | 0.662 | 884 | 475 | 414 – 558 | 1.006 | 0 |
| 16 | `fit_fake` | 2.6 | 1.07 | 0.656 | 2151 | 1241 | 1103 – 1287 | 1.007 | 0 |
| 16 | `fit_3` | 2.9 | 0.405 | 0.428 | 3084 | 3721 | 3190 – 4228 | 1.005 | 0 |
| 16 | `fit_floor_sd` | 2.4 | 2.64 | 1.39 | 1110 | 277 | 260 – 330 | 1.009 | 0 |
| 16 | `fit_county_sd` | 3.0 | 1.79 | 1.02 | 1212 | 434 | 369 – 456 | 1.006 | 0 |
| 16 | `fit_t` | 2.9 | 1.33 | 0.932 | 1443 | 635 | 537 – 689 | 1.007 | 0 |
| 16 | `fit_init` | 3.5 | 0.526 | 0.536 | 1492 | 1415 | 1253 – 1574 | 1.006 | 0 |
| 17 | `fit_simple` | 3.9 | 2.61 | 1.61 | 741 | 178 | 155 – 206 | 1.007 | 0 |
| 17 | `fit_corr` | 4.5 | 2.93 | 1.74 | 540 | 115 | 114 – 135 | 1.007 | 0 |
| 17 | `fit_wishart` | 6.6 | 8.72 | 7.34 | 733 | 44.6 | 39.4 – 49.1 | 1.011 | 0 |
| 17 | `fit_winter` | 6.7 | 5.57 | 3.05 | 490 | 58.4 | 57.7 – 59.4 | 1.008 | 0 |
| 17 | `fit_simple_u` | 3.9 | 2.74 | 1.73 | 875 | 194 | 159 – 225 | 1.007 | 0 |
| 17 | `fit_corr_u` | 4.5 | 2.92 | 1.76 | 741 | 160 | 89.3 – 209 | 1.011 | 0 |
| 17 | `fit_multi` | 6.7 | 5.63 | 2.79 | 599 | 61.9 | 61.2 – 71.5 | 1.011 | 0 |
| 17 | `fit_pilots` | 4.0 | 0.307 | 0.274 | 970 | 1523 | 1480 – 1953 | 1.009 | 1 |
| 17 | `fit_election` | 5.9 | 58.1 | 59.5 | 965 | 7.93 | 7.69 – 11.5 | 1.008 | 0 |
| 17 | `fit_stops` | 4.2 | 0.576 | 0.784 | 684 | 503 | 450 – 606 | 1.008 | 0 |
| 17 | `fit_votes` | 4.8 | 44.4 | 16.6 | 1398 | 22.7 | 22.6 – 25.5 | 1.004 | 0 |
| 17 | `fit_latent` | 6.6 | 81.6 | 59.7 | 671 | 4.84 | 3.26 – 5.87 | 1.010 | 0 |
| 17 | `fit_robit` | 6.9 | 96.3 | 98.6 | 609 | 3.8 | 3.07 – 3.87 | 1.010 | 6 |
| 18 | `fit_1` | 4.5 | 1.09 | 0.667 | 1624 | 932 | 898 – 988 | 1.009 | 0 |
| 18 | `fit_2` | 4.5 | 1.72 | 1.06 | 978 | 352 | 340 – 376 | 1.005 | 0 |
| 18 | `fit_cens` | 2.8 | 4.08 | 2.45 | 2870 | 443 | 423 – 473 | 1.004 | 0 |
| 18 | `fit_lccdf` | 3.2 | 0.724 | 0.483 | 3961 | 3469 | 2811 – 3824 | 1.003 | 0 |
| 18 | `fit_net` | 6.1 | 16.2 | 13.3 | 2361 | 80.2 | 76.7 – 97.1 | 1.006 | 0 |
| 19 | `fit_uncentered` | 4.4 | 4.27 | 3.96 | 788 | 101 | 65.8 – 110 | 1.006 | 0 |
| 19 | `fit_centered` | 4.4 | 0.472 | 0.283 | 3757 | 5084 | 4786 – 5843 | 1.002 | 0 |
| 19 | `fit_nested` | 3.7 | 0.377 | 0.461 | 1308 | 1567 | 1127 – 1666 | 1.006 | 0 |
| 19 | `fit_redundant` | 2.6 | 0.83 | 1.03 | 5 | 2.5 | 2.27 – 2.81 | 3.528 | 0 |
| 19 | `fit_standard` | 2.5 | 0.65 | 0.538 | 1689 | 1417 | 1290 – 1621 | 1.006 | 0 |
| 19 | `fit_pilots_redundant` | 4.2 | 4.14 | 4.52 | 5 | 0.514 | 0.503 – 0.626 | 3.573 | 871 |
| 19 | `fit_election` | 6.8 | 76.6 | 87.5 | 994 | 5.97 | 5.82 – 6.55 | 1.007 | 0 |
| 19 | `fit_pilots_expanded` | 4.4 | 1.24 | 1.5 | 163 | 65.1 | 32.3 – 89.1 | 1.026 | 10 |
| 19 | `fit_pilots_standard` | 2.7 | 0.373 | 0.325 | 929 | 1230 | 1185 – 1575 | 1.008 | 0 |
| 19 | `fit_irt` | 4.9 | 4.51 | 3.89 | 1053 | 128 | 126 – 178 | 1.006 | 0 |
| 19 | `fit_schools` | 3.2 | 0.102 | 0.076 | 1488 | 8352 | 7479 – 9660 | 1.005 | 0 |
| 19 | `fit_cauchy` | 2.3 | 0.084 | 0.089 | 1903 | 11718 | 9732 – 12260 | 1.003 | 0 |
| 19 | `fit_direct` | 2.2 | 0.062 | 0.075 | 1665 | 11230 | 10654 – 12708 | 1.003 | 0 |
| 19 | `fit_three` | 3.2 | 0.247 | 1.52 | 1021 | 556 | 390 – 1114 | 1.009 | 38 |
| 19 | `fit_three_cauchy` | 2.3 | 0.122 | 0.598 | 4322 | 5186 | 4401 – 6449 | 1.002 | 7 |
| 20 | `fit_cd4` | 5.0 | 1.16 | 1.06 | 840 | 380 | 369 – 507 | 1.006 | 0 |
| 20 | `fit_fake` | 5.0 | 4.02 | 3.22 | 971 | 141 | 106 – 143 | 1.004 | 0 |
| 21 | `fit_radon` | 4.1 | 1.76 | 1.69 | 1057 | 302 | 290 – 340 | 1.005 | 0 |
| 21 | `fit_pilots` | 3.9 | 0.319 | 0.29 | 970 | 1479 | 1416 – 1850 | 1.009 | 1 |
| 21 | `fit_slopes` | 3.5 | 4.51 | 4.0 | 639 | 79.9 | 79.7 – 97.9 | 1.009 | 0 |
| 21 | `fit_no_floor` | 4.1 | 1.82 | 1.88 | 839 | 241 | 233 – 243 | 1.009 | 0 |
| 21 | `fit_x_mean` | 4.1 | 1.94 | 1.91 | 983 | 254 | 233 – 348 | 1.005 | 0 |
| 21 | `fit_theta` | 4.0 | 0.072 | 0.088 | 1702 | 10482 | 9635 – 13212 | 1.004 | 0 |
| 22 | `fit_anova` | 4.1 | 0.416 | 0.351 | 1545 | 2002 | 1912 – 2189 | 1.008 | 0 |
| 23 | `fit_grades` | 4.0 | 1.84 | 0.984 | 753 | 279 | 236 – 314 | 1.008 | 0 |
| 23 | `fit_simple` | 3.7 | 1.26 | 0.629 | 1087 | 581 | 555 – 676 | 1.007 | 0 |
| 23 | `fit_grades_pre` | 3.6 | 4.84 | 3.06 | 763 | 87.3 | 87.1 – 97.3 | 1.007 | 0 |
| 23 | `fit_subsidy` | 4.1 | 1.46 | 0.766 | 1784 | 790 | 606 – 845 | 1.005 | 0 |
| 23 | `fit_ses` | 6.7 | 8.29 | 6.57 | 1198 | 81.9 | 72.6 – 86.5 | 1.006 | 0 |
| 23 | `fit_ses_pre` | 7.0 | 16.9 | 7.54 | 1198 | 54.5 | 51.4 – 56.3 | 1.005 | 0 |
| 24 | `fit_logit` | 3.1 | 0.71 | 0.717 | 1733 | 1215 | 1172 – 1244 | 1.003 | 0 |
| 24 | `fit_log` | 3.3 | 0.287 | 0.301 | 1594 | 2688 | 2541 – 3034 | 1.003 | 0 |
| 24 | `fit_rate` | 2.9 | 1.03 | 0.636 | 1290 | 831 | 501 – 1063 | 1.006 | 0 |
| 24 | `fit_full` | 5.3 | 4.38 | 3.9 | 1063 | 142 | 111 – 152 | 1.005 | 0 |
| 25 | `fit_earnings` | 6.4 | 0.055 | 0.415 | 8221 | 17307 | 15738 – 17897 | 1.006 | 0 |
| 25 | `fit_sign` | 3.5 | 0.181 | 0.222 | 5772 | 14613 | 13785 – 15715 | 1.004 | 0 |
| 25 | `fit_ifpos` | 6.4 | 0.048 | 0.412 | 7246 | 15132 | 14471 – 17516 | 1.005 | 0 |

## Not timed

The optimizations (`Optimize()`) in chapters 18 and 24 are not timed, and chapters 2 and 11 have no Stan models.
