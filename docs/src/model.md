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

## Zoom in on one connection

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

Read [Leaf Appearance and Expansion](@ref garlic-leaves) to see where the green
area comes from, then [Bulb Dry Mass](@ref garlic-bulb) to see how a growth
rate becomes an organ mass.
