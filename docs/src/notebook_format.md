# Notebook file format

The notebooks are saved in the file format of [Pluto](https://plutojl.org) 1.1.2. Pluto rewrites a notebook file when it opens the notebook. If the file is already in the format of that Pluto version, the rewritten file is the same and git shows no change.

## What is in the file

A notebook is a plain Julia file, which Julia can also run without Pluto. It has these parts:

```
### A Pluto.jl notebook ###
# v1.1.2

using Markdown
using InteractiveUtils

# ╔═╡ 07becf27-d0d8-5251-b69e-0c8118ecd293
using Pkg

# ╔═╡ 7109ce8f-0607-5b83-a064-bca37104de1b
md"## 14-Multilevel logistic regression."

# ╔═╡ Cell order:
# ╟─7109ce8f-0607-5b83-a064-bca37104de1b
# ╠═07becf27-d0d8-5251-b69e-0c8118ecd293
```

* **The version line**, the second line, names the Pluto version that saved the file.
* **The cells** each start with `# ╔═╡` and the cell's id. They are in the order in which they have to run: first the cells with `using` or `import`, then every cell after the cells it depends on.
* **The cell order**, at the end, is the order in which Pluto shows the cells. `╠═` is a cell with its code shown, `╟─` a cell with its code hidden.

So a cell can be in another place in the file than on the page. To move a cell on the page, move it in Pluto, or move its line in the cell order.

A disabled cell has the line `# ╠═╡ disabled = true` below its id, and its code is between `#=╠═╡` and `╠═╡ =#`.

Pluto can also store a notebook's packages in the file (`PLUTO_PROJECT_TOML_CONTENTS` and `PLUTO_MANIFEST_TOML_CONTENTS`). These notebooks don't have that part, because they activate the environment of their project with `Pkg.activate`.

## When git shows a change you did not make

Look at the change with `git diff`. If only the version line and the places of cells changed, Pluto made it and it can be discarded:

```
$ git restore "notebooks/ARM/14-Multilevel logistic regression.jl"
```

Close the notebook in Pluto first, because Pluto can save it again.

## After an upgrade of Pluto

A new Pluto version writes its own number in the version line, so every notebook you open shows a change. To avoid that, save all notebooks of a project once with the new version, and commit them separately from other changes. This does it without running the notebooks. Start Julia in the project's folder, with an environment that includes Pluto:

```julia
using Pluto

for file in readdir("notebooks/ARM"; join = true)
    endswith(file, ".jl") || continue
    nb = Pluto.load_notebook_nobackup(file)
    topology = Pluto.updated_topology(nb.topology, nb, nb.cells)
    # Pluto leaves disabled cells out when it determines the order of the cells
    nb.topology = Pluto.PlutoDependencyExplorer.exclude_roots(topology, filter(Pluto.is_disabled, nb.cells))
    Pluto.save_notebook(nb, file)
end
```

These are internal functions of Pluto, checked with version 1.1.2; a later version may need a change. Check with `git diff` that only the version line and the places of cells changed, and [run the notebooks](@ref "Testing the notebooks") before you commit. Then update the version number at the top of this page.
