# Makes the csv files in data/ from the example data of the ARM website
# (http://www.stat.columbia.edu/~gelman/arm/examples/).
#
#   julia --project=scripts -e 'using Pkg; Pkg.instantiate()'
#   julia --project=scripts scripts/convert_data.jl ~/Projects/R/ARM_Data ~/Projects/R/ARM
#
# The arguments are the folder with the data and the folder with the R scripts (two
# files of chapter 3 are there). All files get the same layout: comma separated, a missing
# value is an empty field, R's row names are dropped, and column names are in lower case
# with `_` for `.` (except in the sis file).
#
# Not made here: Death/polls.csv, KidIQ/kidiq.csv, earnings/heights.csv, nes/nes.csv,
# radon/*.csv and wells/wells.csv, which come from RegressionAndOtherStories.jl.

using CSV, DataFrames, ReadStatTables

const SRC, RSRC = expanduser.(ARGS)
const DATA = joinpath(@__DIR__, "..", "data")

cleanname(s) = lowercase(strip(replace(strip(s), r"[^A-Za-z0-9_]+" => "_"), '_'))

function save(df, parts...; names_as_is = false)
    path = joinpath(DATA, parts...)
    mkpath(dirname(path))
    CSV.write(path, names_as_is ? df : rename(df, cleanname.(names(df))))
    println(rpad(joinpath(parts...), 36), nrow(df), " × ", ncol(df))
end

# A field as a number if it is one; "NA" and "" are missing
function value(s; commas = false)
    s = strip(s, ['"', ' '])
    (s == "NA" || s == "") && return missing
    t = commas ? replace(s, "," => "") : s
    something(tryparse(Int, t), tryparse(Float64, t), String(s))
end

# R's read.table: fields separated by white space, or by `delim`, with optional quotes.
# A header that is one shorter than the rows means that the rows start with a row name.
function read_table(path; delim = nothing, header = nothing, skip = 0, commas = false)
    fields(l) = isnothing(delim) ? [m.match for m in eachmatch(r"\"[^\"]*\"|\S+", l)] :
        split(l, delim)
    lines = filter(!isempty ∘ strip, readlines(path))[(skip + 1):end]
    if isnothing(header)
        header = [strip(f, ['"', ' ']) for f in fields(popfirst!(lines))]
    end
    rows = [value.(fields(l); commas) for l in lines]
    offset = length(first(rows)) - length(header)
    offset in (0, 1) && allequal(length.(rows)) || error("$path: rows differ in length")
    DataFrame([h => identity.([r[j + offset] for r in rows]) for (j, h) in enumerate(header)])
end

read_stata(path) = DataFrame(readstat(path))
# Stata's labelled values as plain values, and whole numbers as integers
plain(df) = mapcols(whole ∘ (c -> [ismissing(x) ? missing : unwrap_value(x) for x in c]), df)
whole(c) = nonmissingtype(eltype(c)) <: AbstractFloat && all(isinteger, skipmissing(c)) ?
    [ismissing(x) ? missing : Int(x) for x in c] : c
unwrap_value(x) = x isa LabeledValue ? unwrap(x) : x

# Chapter 3
for (from, to) in ("kid.iq.txt" => "kid_iq.csv", "kid.iq.ext.val.txt" => "kid_iq_ext_val.csv")
    df = read_table(joinpath(RSRC, "Ch.3", "Data for figure 3.13", from); delim = '\t')
    save(select(df, Not("row.names")), "KidIQ", to)
end

# Chapter 4
save(read_table(joinpath(SRC, "mesquite", "mesquite.dat")), "mesquite", "mesquite.csv")

# Chapter 7: one file per election year. -9, not available, is kept, as in the R scripts
congress = mapreduce(vcat, 1896:2:1992) do year
    df = read_table(joinpath(SRC, "congress", "cong3", "$year.asc");
        header = ["state", "district", "inc", "dem_votes", "rep_votes"])
    insertcols(df, 1, :year => year)
end
save(congress, "congress", "congress.csv")

# Chapter 8
save(read_table(joinpath(SRC, "simulation", "gradesW4315.dat")), "simulation", "grades.csv")
light = [parse(Int, x) for l in readlines(joinpath(SRC, "lightspeed", "lightspeed.dat"))[5:end]
    for x in split(l)]
save(DataFrame(y = light), "lightspeed", "lightspeed.csv")
save(select(CSV.read(joinpath(SRC, "roaches", "roachdata.csv"), DataFrame;
    missingstring = ["", "NA"]), Not(1)), "roaches", "roachdata.csv")
save(read_table(joinpath(SRC, "unemployment", "unemployment.dat"); commas = true),
    "unemployment", "unemployment.csv")

# Chapters 9 and 23
save(read_table(joinpath(SRC, "electric.company", "electric.dat")), "electric", "electric.csv")

# Chapters 10 and 23
save(read_table(joinpath(SRC, "ideology", "ideo2.dat")), "ideology", "ideo2.csv")
save(plain(read_stata(joinpath(SRC, "sesame", "sesame.dta"))), "sesame", "sesame.csv")

# Chapter 11
save(read_table(joinpath(SRC, "smoking", "smoke_pub.dat"); delim = '\t'), "smoking", "smoke_pub.csv")

# Chapters 13, 17, 19 and 22
save(read_table(joinpath(SRC, "pilots", "pilots.dat"); delim = '\t'), "pilots", "pilots.csv")

# Chapters 14 and 17
for (from, to) in ("polls" => "polls", "census88" => "census88", "presvote" => "presvote")
    save(plain(read_stata(joinpath(SRC, "election88", "$from.dta"))), "election88", "$to.csv")
end
save(read_table(joinpath(SRC, "election88", "polls.subset.dat")), "election88", "polls_subset.csv")

# Chapter 18: height (feet and inches) and weight from fixed columns; blank is missing
wfw = [(feet = value(l[144:144]), inches = value(l[145:146]), weight = value(l[147:149]))
    for l in rpad.(readlines(joinpath(SRC, "earnings", "wfw90.dat")), 149)]
save(DataFrame(wfw), "earnings", "heightweight.csv")

# Chapter 19
save(read_table(joinpath(SRC, "schools", "schools.dat")), "schools", "schools.csv")

# Chapter 20
save(CSV.read(joinpath(SRC, "cd4", "allvar.csv"), DataFrame; stripwhitespace = true),
    "cd4", "allvar.csv")

# Chapter 21
save(read_table(joinpath(SRC, "chicks", "chickens.dat")), "chicks", "chickens.csv")

# Chapter 24: 1 for a shock (S), 0 for an avoidance (.)
dogs = [split(l) for l in readlines(joinpath(SRC, "dogs", "dogs.dat"))[3:end] if !isempty(strip(l))]
save(DataFrame([["dog" => [parse(Int, d[1]) for d in dogs]];
    ["trial_$t" => [Int(d[t + 2] == "S") for d in dogs] for t in 0:24]]), "dogs", "dogs.csv")

# Chapter 25. Some names differ only in case (b12, B12), so they are kept as they are
save(CSV.read(joinpath(SRC, "sis", "siswave3v4impute3.csv"), DataFrame;
    missingstring = ["", "NA"]), "sis", "siswave3v4impute3.csv"; names_as_is = true)
