# [Leaf Appearance and Expansion](@id garlic-leaves)

A new leaf tip changes the number of visible leaves at once. Its contribution
to photosynthesis grows gradually as the blade expands, and declines as the
blade ages. This is why counting leaves and measuring green area answer
different questions about the same plant.

## Follow the leaves through a season

Use the post-planting table `season` from [Run a Season](@ref garlic-first-run).
These are not three separate groups: a leaf that drops is still counted as
having appeared. The mature and dropped series count leaves whose respective
states have been reached. Subtract dropped from appeared to count the leaves
that have appeared and have not yet dropped.

```@setup leaves
using Cropbox, Garlic
import Dates
result = simulate(Garlic.Model;
    config = Garlic.Examples.AoB.KM_2014_P2_SR0,
    stop = "calendar.count",
    snap = s -> Dates.hour(s.calendar.time') == 12,
    target = [:DAP, :leaves_appeared, :leaves_mature, :leaves_dropped, :green_leaf_area],
)
season = result[result.DAP .> 0u"d", :]
```

```@example leaves
visualize(season, :DAP, [:leaves_appeared, :leaves_mature, :leaves_dropped];
    backend = :Makie,
    kind = :step,
    names = ["Appeared", "Mature", "Dropped"],
    colors = [:darkgreen, :midnightblue, :sienna],
    linestyle = [:solid, :dash, :dashdot],
    xlab = "Days after planting",
    ylab = "Leaves per plant",
)
```

The first staircase rises when new tips appear. The other two follow as
leaves finish expanding and eventually drop. Now look at area instead:

```@example leaves
visualize(season, :DAP, :green_leaf_area;
    backend = :Makie,
    kind = :line,
    color = :darkgreen,
    legend = false,
    xlab = "Days after planting",
    ylab = "Green leaf area per plant",
)
```

In this run the area peaks after all leaf tips have appeared, then declines
while the appeared count stays constant. A senescing leaf loses green area
before it drops. These plots
correspond to the model trajectories in panels 3D and 4D of the
[leaf development study](https://doi.org/10.1093/aob/mcz060); the plots here
are simulations, not the field observations.

## How does a leaf enter the canopy?

1. `Garlic.Phenology` keeps track of initiation and appearance. An initiated
   leaf is not necessarily visible. After emergence, the temperature response
   helps determine how quickly successive leaf tips appear.
2. The plant produces ranked `NodalUnit` systems, each containing a `Leaf` and
   a `Sheath`. A leaf appears when its rank is reached. The leaf's elongation
   rate and duration determine its length; a length–area relationship gives
   blade area, with modifiers for the growing conditions.
3. `Garlic.Leaf` multiplies blade area by the remaining green fraction.
   `Garlic.Area` sums the individual green areas into `green_leaf_area` and
   scales by plant density to obtain `LAI`. It does **not** derive new leaf
   area by multiplying accumulated leaf mass by a fixed specific leaf area.

The diagram below shows the systems and mixins that make up the
leaf-appearance calculation. It describes the code for any plant; it does
not show how many leaves grew on the simulated plant. Use the count plot
above for that question.

```@example leaves
visualize(Garlic.LeafAppearance; kind = :hierarchy)
```

For the settings that affect **how large** a leaf can grow and **how fast** it
elongates, see [Configure a Run](@ref garlic-config). To follow assimilated
carbon into the bulb, continue to [Bulb Dry Mass](@ref garlic-bulb).
