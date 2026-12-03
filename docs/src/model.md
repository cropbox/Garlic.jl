# [From Weather to Bulb](@id garlic-model)

The first run treated `Garlic.Model` as a single plant. Inside it, two things
change together: **which organs the plant has** and **how much carbon can go
into them**. The same weather can have a different effect early in the season,
when little green area intercepts light, and later, when a canopy is present
and a larger share of growth goes to the bulb.

| Process | Where to look in Garlic | What passes to the next process |
|:--|:--|:--|
| Weather and development | `Weather`, `Sun`, `Phenology` | Hourly weather and day length drive development. Leaf initiation determines which nodal units can be produced; leaf appearance determines which leaf tips have emerged. |
| Leaf and canopy growth | `NodalUnit`, `Leaf`, `Area` | Each nodal unit has a leaf and a sheath. Sum the green areas of the leaves and multiply by plant density to get canopy leaf area index (`LAI`). |
| Light and assimilation | `Radiation`, `Photosynthesis` | Sunlit and shaded foliage contribute to canopy photosynthesis. Assimilated carbon becomes available to the plant. |
| Carbon and dry mass | `Carbon`, `Mass`, `Plant` | Respiration and growth conversion affect how much carbon can be distributed. The developmental phase determines the shares for the organs. Mass per plant and yield per unit ground area are separate outputs. |

## From the leaf to the canopy

How does leaf area measured on one plant enter a calculation for the whole
canopy? Ask for the inputs of one output in `Garlic.Area`:

```@example canopy
using Cropbox, Garlic
visualize(Garlic.Area, :LAI; direction = :up)
```

Here `green_leaf_area` is area per plant and `PD` is the current number of
plants per unit ground area. Their product is leaf area per ground area,
not the number of leaves. The dependency diagram shows the inputs to this
calculation, not a time series or a drawing of an individual plant.

## From the canopy to one plant

The canopy has two light environments. Garlic runs the same gas-exchange
model for sunlit and shaded foliage, using the light and leaf area of each.
Which of those results enters the plant's carbon supply?

```@example canopy
g = visualize(Garlic.Photosynthesis, :gross_assimilation; direction = :up, depth = 2)
Cropbox.writeimage("assets/canopy-assimilation.svg", g) # hide
nothing # hide
```

![Inputs to gross assimilation: sunlit and shaded gas exchange feed canopy CO₂ uptake, which is converted to a per-plant rate](assets/canopy-assimilation.svg)

`A_gross` adds the two contributions **per unit ground area**. Dividing by
plant density (`PD`) and converting the CO₂ uptake to carbohydrate with
`CH2O_weight` gives `gross_assimilation` **per plant**. It is a rate, not
the dry mass already in an organ.

For the whole model, [open the system hierarchy as a zoomable SVG](assets/model-hierarchy.svg).
Solid links show contained system types; dashed links show mixins. A type
such as `NodalUnit` appears once even when the simulated plant has several
nodes. This diagram labels systems by name; the boxes in the
[leaf appearance flow diagram](@ref garlic-appearance-flow) show calculations
within a single update instead. To draw the hierarchy:

```@example canopy
g = visualize(Garlic.Model; kind = :hierarchy)
Cropbox.writeimage("assets/model-hierarchy.svg", g) # hide
nothing # hide
```

Read [Leaf Appearance and Expansion](@ref garlic-leaves) to see where the green
area comes from, then [Bulb Dry Mass](@ref garlic-bulb) to see how a growth
rate becomes an organ mass.
