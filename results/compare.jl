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
elseif chapter == "05"
    w = DataFrame(switch = Float64.(wells.switch), dist100 = wells.dist100, arsenic = wells.arsenic)
    compare("rvote ~ income, 1992", nes_fit, ["alpha", "beta"], nes_lm)
    compare("switch ~ dist", wells_01_fit, ["alpha", "beta[1]"], wells_01_lm)
    b = ["beta[1]", "beta[2]", "beta[3]"]
    compare("switch ~ dist100 + arsenic", wells_a_fit, b,
        glm(@formula(switch ~ dist100 + arsenic), w, Binomial()))
    compare("switch ~ dist100 + log(arsenic)", wells_la_fit, b,
        glm(@formula(switch ~ dist100 + log(arsenic)), w, Binomial()))
elseif chapter == "12"
    pooled = lm(@formula(log_radon ~ floor), radon)
    compare("complete pooling, floor", complete_pooling_one_predictor_fit, ["alpha", "beta[1]"], pooled)
    compare("complete pooling, floor (12.5)", y_x_fit, ["beta[1]", "beta[2]"], pooled)
    compare("partial pooling", partial_pooling_no_predictor_fit, ["mu_a"], partial_pooling_no_predictor_mm)
    compare("partial pooling, floor", partial_pooling_one_predictor_fit, ["mu_a", "beta[1]"],
        partial_pooling_one_predictor_mm)
elseif chapter == "13"
    m = fit(MixedModel, @formula(log_radon ~ 1 + floor + (1 | county)), radon; REML = true)
    compare("varying intercepts, floor", m0_fit, ["mu_a", "beta[1]"], m)
else
    println("No Stan models to compare")
end
