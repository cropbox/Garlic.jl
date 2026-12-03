# Garlic.jl

Garlic.jl simulates the development and growth of hardneck garlic. Starting
with hourly weather and a planting date, you can follow individual leaves as
they appear, the green canopy as it expands and ages, and the dry matter that
accumulates in the bulb.

**Start with [Run a Season](@ref garlic-first-run).** The weather and cultivar
are included. You will plot leaf and bulb dry mass without writing any model
equations. Then follow that result [inside the plant](@ref garlic-model), or
[change the configuration](@ref garlic-config) for a different run.

## Where the model comes from

The [original C++ model](https://github.com/uwkimlab/cropbox-garlic) and the
[*Annals of Botany* study](https://doi.org/10.1093/aob/mcz060) describe leaf
development and expansion. The [*Frontiers in Plant Science* study](https://doi.org/10.3389/fpls.2022.783810)
describes the integrated biomass and yield model implemented in Cropbox.

[Cropbox Workshop 2025](https://github.com/cropbox/cropbox-workshop-2025)
includes a [garlic notebook](https://github.com/cropbox/cropbox-workshop-2025/blob/main/02-Garlic.ipynb)
that extends the exercise to planting dates and field observations. For the Julia
framework shared with other crop models, see the
[Cropbox manual](https://cropbox.github.io/Cropbox.jl/stable/).
