# [Run a Season](@id garlic-first-run)

When does the bulb start gaining dry matter faster than the leaves? Run a
season of the Korean Mountain cultivar grown in Seattle and read the two
curves. Both the weather file and the planting configuration come with Garlic.

Install the packages once in a Julia environment:

```julia
using Pkg
Pkg.add(["Cropbox", "Garlic"])
```

## Run the plant

```@example season
using Cropbox, Garlic
import Dates

config = Garlic.Examples.AoB.KM_2014_P2_SR0
result = simulate(Garlic.Model;
    config,
    stop = "calendar.count",
    snap = s -> Dates.hour(s.calendar.time') == 12,
);
nothing # hide
```

The model updates hourly. `stop` runs to the end of the configured weather
calendar; `snap` saves only the update at local noon. The apostrophe in
`s.calendar.time'` reads the current value of the model clock. Saving fewer
rows does not change the model's time step.

## Read the result

`DAP` is days after planting. The weather starts before planting, when `DAP`
stays at zero. Keep the positive days so each point on the horizontal axis
corresponds to a different day:

```@example season
season = result[result.DAP .> 0u"d", :];
@assert !isempty(season) && allunique(season.DAP) # hide
components = season.bulb_structural_mass .+ season.nonstructural_carbon_mass # hide
@assert all(isapprox.(season.bulb_mass, components)) # hide
last(season, 1)[:, [:DAP, :leaf_mass, :bulb_mass, :total_mass]]
```

```@example season
p = visualize(season, :DAP, [:leaf_mass, :bulb_mass, :total_mass];
    backend = :Makie,
    kind = :line,
    names = ["Leaf", "Bulb", "Whole plant"],
    colors = [:darkgreen, :sienna, :midnightblue],
    linestyle = [:dash, :solid, :dashdot],
    xlab = "Days after planting",
    ylab = "Dry mass per plant",
)
Cropbox.writeimage("assets/season-mass.svg", p) # hide
@assert isapprox(last(season.bulb_mass), 17.575627u"g"; rtol = 1e-6) # hide
nothing # hide
```

![Simulated dry mass of leaves, bulb and whole plant against days after planting](assets/season-mass.svg)

Leaves gain mass before the rapid rise in bulb mass. Later the bulb overtakes
the leaves; by the last saved day it contains about 17.6 g of dry matter per
plant. The whole-plant curve also includes the other organs. These are
simulated dry masses, not measured harvest weights or fresh yield.

Next, [trace the processes behind the curves](@ref garlic-model).
