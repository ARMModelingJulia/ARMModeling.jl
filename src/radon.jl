"""
    minnesota_radon() -> (; houses, counties)

The radon measurements in Minnesota, prepared as in the R scripts of chapters 12 and 16.

* `houses` has a row per house: `county` (number of the county, in order of appearance),
  `floor` (0 for a measurement in the basement, 1 on the first floor), `activity` (radon
  level in pCi/L), `log_radon` (its logarithm, with 0.1 in place of a measurement of 0) and
  `month` (of the start of the measurement).
* `counties` has a row per county: `county`, `name`, `log_uranium` and `n`, the number of
  houses.

### Example
```julia
houses, counties = minnesota_radon()
```
"""
function minnesota_radon()
    radon = CSV.read(arm_datadir("radon", "radon.csv"), DataFrame)
    radon = radon[radon.state .== "MN", :]
    cty = CSV.read(arm_datadir("radon", "cty.csv"), DataFrame)
    uranium = Dict(1000 .* cty.stfips .+ cty.ctfips .=> cty.Uppm)

    names = String.(strip.(radon.county))
    counties = DataFrame(county = eachindex(unique(names)), name = unique(names))
    number = Dict(counties.name .=> counties.county)
    houses = DataFrame(
        county = [number[name] for name in names],
        floor = radon.floor,
        activity = radon.activity,
        log_radon = log.(ifelse.(radon.activity .== 0, 0.1, radon.activity)),
        month = radon.startdt .÷ 10_000)

    fips = 1000 .* radon.stfips .+ radon.cntyfips
    first_house = [findfirst(==(j), houses.county) for j in counties.county]
    counties.log_uranium = [log(uranium[fips[i]]) for i in first_house]
    counties.n = [count(==(j), houses.county) for j in counties.county]
    (; houses, counties)
end

export
    minnesota_radon
