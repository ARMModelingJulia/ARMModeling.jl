# Compare the Stan estimates of the notebooks with least squares, maximum likelihood and
# REML estimates of the same models. Run it for one chapter (see README.md):
#
#   julia --project=$HOME/.julia/dev/ARMCmdStanPluto compare.jl 03
#
# For each model it prints the largest |z| over the regression coefficients, where
# z = (Stan posterior mean - reference estimate) / reference standard error.

using REPL, Printf

chapter = ARGS[1]
folder = expanduser("~/.julia/dev/ARMCmdStanPluto/notebooks/ARM")
notebook = only(filter(f -> startswith(f, chapter * "-") && endswith(f, ".jl"), readdir(folder)))
include(REPL.softscope, joinpath(folder, notebook))

function compare(name, fit, pars, est, se)
    s = fit_summary(fit)
    means = [only(s[s.name .== p, "Mean"]) for p in pars]
    z = (means .- est) ./ se
    @printf("%-45s max |z| %.3f\n", name, maximum(abs, z))
    for (p, m, e, d, zi) in zip(pars, means, est, se, z)
        @printf("    %-10s Stan %12.5g   reference %12.5g (%.3g)   z %6.3f\n", p, m, e, d, zi)
    end
    s = filter(row -> !endswith(row.name, "__"), s)
    @printf("    largest R_hat %.3f\n", maximum(filter(!isnan, s.R_hat)))
end
compare(name, fit, pars, m) = compare(name, fit, pars, coef(m), stderror(m))
# The programs with a design matrix call the coefficients b[1], b[2], ...
compare(name, fit, m) = compare(name, fit, ["a"; ["b[$i]" for i in 1:(length(coef(m)) - 1)]], m)

println("\n===== ", notebook)
if chapter == "03"
    compare("kid_score ~ mom_hs", fit_hs, ["a", "b"], hs_lm)
    compare("kid_score ~ mom_iq", fit_iq, ["a", "b"], iq_lm)
    compare("kid_score ~ mom_hs + mom_iq", fit_hs_iq, ["a", "b_hs", "b_iq"], hs_iq_lm)
    compare("kid_score ~ mom_hs * mom_iq", fit_inter, ["a", "b_hs", "b_iq", "b_hs_iq"], inter_lm)
    compare("ppvt ~ hs + afqt", fit_all, ["a", "b_hs", "b_iq"], all_lm)
elseif chapter == "04"
    d = DataFrame(earn = Float64.(earnings.earn), height = Float64.(earnings.height))
    compare("earn ~ height", earnings_fit, ["a", "b"], lm(@formula(earn ~ height), d))
    compare("kid_score, interaction (4.2)", fit_kid, kid_lm)
    compare("kid_score, centered", fit_kid_c, kid_c_lm)
    compare("kid_score, conventional centering", fit_kid_c2, kid_c2_lm)
    compare("kid_score, standardized", fit_kid_z, kid_z_lm)
    compare("log(earn) ~ height (4.4)", fit_log1, log1_lm)
    compare("log10(earn) ~ height", fit_log10, log10_lm)
    compare("log(earn) ~ height + male", fit_log2, log2_lm)
    compare("log(earn) ~ height * male", fit_log3, log3_lm)
    compare("log(earn) ~ z_height * male", fit_log4, log4_lm)
    compare("log(earn) ~ log(height) + male", fit_log5, log5_lm)
    compare("kid_score ~ mom_work (4.5)", fit_work, work_lm)
    for (i, f, m) in ((1, fit_mes1, mes1_lm), (2, fit_mes2, mes2_lm), (3, fit_mes3, mes3_lm),
            (4, fit_mes4, mes4_lm), (5, fit_mes5, mes5_lm), (6, fit_mes6, mes6_lm))
        compare("mesquite, model $i (4.6)", f, m)
    end
    for yr in 1972:4:2000
        compare("partyid7, $yr (4.7)", partyid_fits[yr], partyid_lm[yr])
    end
elseif chapter == "05"
    w = DataFrame(switch = Float64.(wells.switch), dist100 = wells.dist100, arsenic = wells.arsenic)
    compare("rvote ~ income, 1992", nes_fit, ["alpha", "beta"], nes_lm)
    compare("switch ~ dist", wells_01_fit, ["alpha", "beta[1]"], wells_01_lm)
    b = ["beta[1]", "beta[2]", "beta[3]"]
    compare("switch ~ dist100 + arsenic", wells_a_fit, b,
        glm(@formula(switch ~ dist100 + arsenic), w, Binomial()))
    compare("switch ~ dist100 + log(arsenic)", wells_la_fit, b,
        glm(@formula(switch ~ dist100 + log(arsenic)), w, Binomial()))
    compare("switch ~ dist100 (5.4)", fit_d100, d100_lm)
    compare("switch ~ dist100 + arsenic", fit_d100_as, d100_as_lm)
    compare("switch ~ dist100 * arsenic (5.5)", fit_inter, inter_lm)
    compare("switch, centered interaction", fit_inter_c, inter_c_lm)
    compare("switch, with assoc and educ4", fit_assoc, assoc_lm)
    compare("switch, with educ4", fit_educ, educ_lm)
    compare("switch, all interactions", fit_educ_inter, educ_inter_lm)
    compare("switch, log(arsenic) (5.6)", fit_log_as, log_as_lm)
    compare("switch ~ dist100 + arsenic + educ4 (5.7)", fit_avg, avg_lm)
    compare("switch, with interaction (5.7)", fit_avg_inter, avg_inter_lm)
    println("Exercise 5.11 has normal(0, 2.5) priors, so it is not compared.")
elseif chapter == "06"
    compare("roaches, Poisson (6.2)", fit_pois, pois_lm)
    compare("switch ~ dist100, probit (6.4)", fit_probit, ["a", "b"], probit_lm)
    compare("any earnings ~ height + male (6.7)", fit_mixed, ["a1", "b1_height", "b1_male"], pos_lm)
    compare("log(earn) ~ height + male (6.7)", fit_mixed, ["a2", "b2_height", "b2_male"], amount_lm)
    compare("switch ~ dist100, logit (6.8)", fit_logit, ["a", "b"], logit_lm)
elseif chapter == "07"
    compare("log(earn) ~ height * male (7.2)", fit_earn, ["a", "b_height", "b_male", "b_height_male"], earn_lm)
    compare("1988 elections (7.3)", fit_vote, ["a", "b_v86", "b_inc"], vote_lm)
    compare("switch ~ dist (7.4)", fit_switch, ["a", "b"], switch_lm)
    compare("any earnings ~ height + male (7.4)", fit_compound, ["a1", "b1_height", "b1_male"], pos_lm)
    compare("log(earn) ~ height + male (7.4)", fit_compound, ["a2", "b2_height", "b2_male"], amount_lm)
elseif chapter == "08"
    compare("fake data, y ~ x (8.1)", fit_fake, fake_lm)
    compare("final ~ midterm (8.2)", fit_grades, grades_lm)
    compare("speed of light (8.3)", fit_light, ["mu"], light_lm)
    compare("roaches, Poisson (8.3)", fit_pois, pois_lm)
    compare("unemployment, autoregression (8.4)", fit_ar, ["a", "b"], ar_lm)
elseif chapter == "09"
    for (name, fits, ms) in (("treatment (9.3)", treat_fits, treat_lm), ("treatment + pre_test (9.3)", pre_fits, pre_lm),
            ("treatment * pre_test (9.4)", inter_fits, inter_lm), ("supp + pre_test (9.5)", supp_fits, supp_lm)), k in 1:4
        compare("grade $k, $name", fits[k], ms[k])
    end
elseif chapter == "10"
    compare("propensity score, simulated (10.3)", fit_ps, ps_lm)
    compare("simulated, all data (10.3)", fit_all, all_lm)
    compare("simulated, matched data (10.3)", fit_matched, matched_lm)
    compare("ideology, near 0.5 (10.4)", fit_rd_near, rd_near_lm)
    compare("ideology, all data", fit_rd_all, rd_all_lm)
    compare("ideology, interaction", fit_rd_inter, rd_inter_lm)
    compare("ideology, two slopes", fit_rd_z, rd_z_lm)
    compare("regular ~ encour (10.5)", fit_watched, watched_lm)
    compare("postlet ~ encour (10.5)", fit_score, score_lm)
    for (name, fit, iv) in (("without", fit_iv_simple, iv_simple), ("with", fit_iv_adjusted, iv_adjusted))
        compare("instrumental variables, $name covariates", fit, ["b_watched"], [iv.estimate], [iv.se_adjusted])
    end
elseif chapter == "12"
    pooled = lm(@formula(log_radon ~ floor), radon)
    compare("complete pooling, floor", complete_pooling_one_predictor_fit, ["alpha", "beta[1]"], pooled)
    compare("complete pooling, floor (12.5)", y_x_fit, ["beta[1]", "beta[2]"], pooled)
    compare("partial pooling", partial_pooling_no_predictor_fit, ["mu_a"], partial_pooling_no_predictor_mm)
    compare("partial pooling, floor", partial_pooling_one_predictor_fit, ["mu_a", "beta[1]"],
        partial_pooling_one_predictor_mm)
    compare("with uranium (12.6)", fit_u, ["g_0", "b", "g_1"], full_model)
elseif chapter == "13"
    m = fit(MixedModel, @formula(log_radon ~ 1 + floor + (1 | county)), radon; REML = true)
    compare("varying intercepts, floor", m0_fit, ["mu_a", "beta[1]"], m)
    compare("varying slopes", fit_m3, ["G[1,1]", "G[2,1]"], m3)
    compare("varying slopes, with uranium", fit_m4, ["G[1,1]", "G[1,2]", "G[2,1]", "G[2,2]"], m4)
    compare("pilots, groups and scenarios (13.5)", fit_pilots, ["mu"], pilots_mm)
    println("The earnings models are not compared: the REML estimates are singular.")
elseif chapter == "14"
    compare("black + female, by state", fit_m1, ["b_0", "b_black", "b_female"], m1)
    compare("the fuller model", fit_m2, ["b_black", "b_female", "b_v_prev", "b_female_black"], coef(m2)[2:end], stderror(m2)[2:end])
elseif chapter == "16"
    compare("varying intercepts, floor (16.3)", fit_1, ["mu_a", "b"], radon_1_mm)
    compare("complete pooling (16.5)", fit_pooled, ["a", "b"], pooled_lm)
    compare("no pooling", fit_unpooled, ["b"; ["a[$j]" for j in 1:85]], unpooled_lm)
    compare("floor * winter", fit_winter, ["b[$k]" for k in 1:4], winter_lm)
    compare("with uranium", fit_2, ["g_0", "b", "g_1"], radon_2_mm)
elseif chapter == "17"
    compare("no correlation (17.1)", fit_simple, ["g_a[1]", "g_b[1]"], simple_mm)
    compare("with a correlation", fit_corr, ["g_a[1]", "g_b[1]"], corr_mm)
    compare("scaled inverse-Wishart", fit_wishart, ["mu[1]", "mu[2]"], corr_mm)
    compare("with winter", fit_winter, ["G[1,1]", "G[2,1]", "b_0[1]"], winter_mm)
    u = ["g_a[1]", "g_b[1]", "g_a[2]", "g_b[2]"]
    compare("uranium, no correlation (17.2)", fit_simple_u, u, simple_u_mm)
    compare("uranium, with a correlation", fit_corr_u, u, corr_u_mm)
    compare("uranium and winter", fit_multi, ["G[1,1]", "G[2,1]", "G[1,2]", "b_0[1]", "G[2,2]"], multi_mm)
    compare("pilots (17.3)", fit_pilots, ["mu"], pilots_mm)
    b = ["b_female", "b_black", "b_v_prev", "b_female_black"]
    est, se = coef(election_mm)[2:end], stderror(election_mm)[2:end]
    compare("election, logit (17.4)", fit_election, b, est, se)
    compare("election, latent data (17.7)", fit_latent, b, est, se)
elseif chapter == "18"
    compare("radon, floor (18.3)", fit_1, ["g[1]", "b"], m1)
    compare("radon, floor and uranium", fit_2, ["g[1]", "b", "g[2]"], m2)
    # The maximum likelihood estimate, with the standard errors of R's optim
    est, se = [mle.a, mle.b], [0.604, 0.161]
    compare("censored weights, latent data (18.5)", fit_cens, ["a", "b"], est, se)
    compare("censored weights, normal_lccdf", fit_lccdf, ["a", "b"], est, se)
elseif chapter == "19"
    compare("kid_score, centered predictors (19.3)", fit_centered, ["a", "b1", "b2", "b12"], centered_lm)
    compare("radon, eta with mean 0 (19.4)", fit_nested, ["mu"], radon_mm)
    compare("radon, standard normal eta", fit_standard, ["mu"], radon_mm)
    compare("pilots, standard normal eta (19.5)", fit_pilots_standard, ["mu"], pilots_mm)
elseif chapter == "20"
    compare("CD4 percentages (20.5)", fit_cd4, ["mu_a", "g_0"], m1)
    compare("simulated study", fit_fake, ["mu_a", "g_0", "g_1[1]"], fake_mm)
elseif chapter == "21"
    compare("pilots (21.2)", fit_pilots, ["mu"], pilots_mm)
    compare("varying slopes, uranium (21.5)", fit_slopes, ["g_a_0", "g_b_0", "g_a_1", "g_b_1"], slopes_mm)
    compare("radon, uranium (21.7)", fit_no_floor, ["g_0", "g[1]"], m1)
    compare("radon, uranium and floor", fit_radon, ["g_0", "g[1]", "b[1]"], m2)
    compare("radon, uranium, floor and x_mean", fit_x_mean, ["g_0", "g[1]", "b[1]", "g[2]"], m3)
elseif chapter == "22"
    compare("radon without predictors (22.4)", fit_anova, ["mu_a"], radon_mm)
elseif chapter == "23"
    theta = ["theta[$k]" for k in 1:4]
    compare("electric, pairs (23.1)", fit_grades, theta, [coef(m)[2] for m in grades_mm], [stderror(m)[2] for m in grades_mm])
    compare("electric, one treatment effect", fit_simple, ["mu_a", "theta", "b_pre_test"], simple_mm)
    compare("electric, pairs and pre-test", fit_grades_pre, theta, [coef(m)[2] for m in grades_pre_mm], [stderror(m)[2] for m in grades_pre_mm])
    compare("subsidy, simulated data (23.3)", fit_subsidy, ["g_0", "g_1", ["b[$k]" for k in 1:5]...], subsidy_mm)
    compare("sesame (23.4)", fit_ses, ["b"], [ses_2sls.estimate], [ses_2sls.se])
    compare("sesame, with the pre-test", fit_ses_pre, ["b"], [ses_pre_2sls.estimate], [ses_pre_2sls.se])
elseif chapter == "24"
    compare("dogs, logistic (24.2)", fit_logit, ["b_0", "b_1", "b_2"], logit_glm)
elseif chapter == "25"
    b(K) = ["a"; ["b[$k]" for k in 1:K]]
    compare("sqrt(earnings), 10 predictors (25.4)", fit_earnings, b(10), lm_imp_2)
    compare("positive earnings", fit_sign, b(8), glm_sign)
    compare("sqrt(earnings), 8 predictors", fit_ifpos, b(8), lm_ifpos)
else
    println("No Stan models to compare")
end
