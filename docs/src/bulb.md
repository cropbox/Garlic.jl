# [Bulb Dry Mass](@id garlic-bulb)

What does each point on the bulb curve in [Run a Season](@ref garlic-first-run)
measure? It is dry mass **per plant**, not the carbon delivered to the bulb
that day, the fresh mass of a bulb, or yield per unit ground area.

## From a rate to a mass

`Garlic.Carbon` accounts for the carbon supply and maintenance respiration.
After conversion to growth, the plant distributes the available material
among roots, leaves, sheaths, the scape and the bulb. The current development
phase selects a row of `partitioning_table`; the bulb column gives its share.
A larger share need not mean faster bulb growth if the carbon supply falls.

| Variable | Meaning in this calculation |
|:--|:--|
| `bulb_carbon` | Rate allocated to bulb growth (g/d per plant). It can change when supply or the developmental phase changes. |
| `bulb_structural_mass` | Dry mass (g per plant) accumulated from that rate over successive updates. |
| `nonstructural_carbon_mass` | Dry-mass equivalent of nonstructural carbon (g per plant). In this implementation the source is the carbon reserve. |
| `bulb_mass` | Sum of the structural and nonstructural terms (g per plant). |

```@example bulb
using Cropbox, Garlic
g = visualize(Garlic.Mass, :bulb_carbon => :bulb_mass; kind = :flow)
Cropbox.writeimage("assets/bulb-flow.svg", g) # hide
nothing # hide
```

![One model update: accumulate structural bulb mass, add nonstructural mass, and save the bulb growth rate](assets/bulb-flow.svg)

[Open the full-size calculation diagram](assets/bulb-flow.svg).

Read down the rows. Cropbox updates the accumulated structural mass using
the rate saved from the previous update, adds the nonstructural term to form
`bulb_mass`, and saves the current rate for the next update. The extra
`nonstructural_carbon_mass` input is shown even though the selected path
starts at `bulb_carbon`. This is a calculation sequence, not a calendar of
growth stages or a picture of carbon moving between organs.

## When does the bulb receive more than the leaves?

```@setup bulb
using Cropbox, Garlic
import Dates
result = simulate(Garlic.Model;
    config = Garlic.Examples.AoB.KM_2014_P2_SR0,
    stop = "calendar.count",
    snap = s -> Dates.hour(s.calendar.time') == 12,
    verbose = false,
    target = [:DAP, :leaf_carbon, :bulb_carbon, :bulb_mass,
        :bulb_structural_mass, :nonstructural_carbon_mass],
)
season = result[result.DAP .> 0u"d", :]
```

Use the same `season` table as in [Run a Season](@ref garlic-first-run).
This time, plot the rates allocated to the two organs rather than their masses:

```@example bulb
p = visualize(season, :DAP, [:leaf_carbon, :bulb_carbon];
    kind = :line,
    ylab = "Allocation rate per plant",
)
Cropbox.writeimage("assets/allocation-rates.svg", p) # hide
nothing # hide
```

![Leaf and bulb allocation rates at local noon through the simulated season](assets/allocation-rates.svg)

Early in vegetative growth the leaf rate is higher. The bulb gets a larger
share after floral initiation, even before the scape is visible. Both rates
can fall together when less carbon is available. The units are grams per
day, but each value is the rate at noon, not the total allocated over that
day.

## Check the output

You can also check the bulb mass definition on every saved day:

```@example bulb
components = season.bulb_structural_mass .+ season.nonstructural_carbon_mass
matches = all(isapprox.(season.bulb_mass, components))
@assert matches # hide
matches
```

This checks how an output is constructed; it does not validate the prediction
against field data. For an area-based comparison, `dry_yield` multiplies
`bulb_mass` by the current plant density. `fresh_yield` then accounts for bulb
moisture. Match the mass basis and units to the measurements before comparing.
[Yun et al. (2022)](@ref garlic-yun-2022) compared simulated biomass and
yield with field measurements.
