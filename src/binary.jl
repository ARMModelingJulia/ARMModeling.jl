"""
    jitter_binary(a, jitt = 0.05)

Move a 0 to a random value in (0, `jitt`) and a 1 to one in (1 - `jitt`, 1), to show
binary data as points in a plot.
"""
jitter_binary(a, jitt = 0.05) = a == 0 ? jitt * rand() : 1 - jitt * rand()

"""
    binned_residuals(x, resid; nbins = floor(Int, sqrt(length(x)))) -> DataFrame

Divide the residuals into `nbins` bins of about equal size, ordered by `x`, as in section
5.6 of the book. Each row holds the averages of `x` and of the residuals in a bin (`xbar`,
`ybar`), the number of points `n` and `se2`, two standard errors of the average residual.
Points with equal `x` are always in the same bin.
"""
function binned_residuals(x, resid; nbins = floor(Int, sqrt(length(x))))
    n = length(x)
    n == length(resid) || throw(ArgumentError("x and resid differ in length"))
    breaks = unique(sort(x)[floor.(Int, n .* (1:(nbins - 1)) ./ nbins)])
    bin = [searchsortedfirst(breaks, xi) for xi in x]
    rows = map(unique(sort(bin))) do b
        i = findall(==(b), bin)
        (xbar = mean(x[i]), ybar = mean(resid[i]), n = length(i),
            se2 = 2std(resid[i]) / sqrt(length(i)))
    end
    DataFrame(rows)
end
