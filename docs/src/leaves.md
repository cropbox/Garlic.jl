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
    verbose = false,
    target = [:DAP, :leaves_appeared, :leaves_mature, :leaves_dropped, :green_leaf_area],
)
season = result[result.DAP .> 0u"d", :]
```

```@example leaves
visualize(season, :DAP, [:leaves_appeared, :leaves_mature, :leaves_dropped];
    kind = :step,
    ylab = "Leaves per plant",
)
```

The first staircase rises when new tips appear. The other two follow as
leaves finish expanding and eventually drop. Now look at area instead:

```@example leaves
visualize(season, :DAP, :green_leaf_area; kind = :line)
```

In this run the area peaks after all leaf tips have appeared, then declines
while the appeared count stays constant. A senescing leaf loses green area
before it drops. [Hsiao et al. (2019)](@ref garlic-hsiao-2019) show these
trajectories alongside the field observations in Figures 3D and 4D. The
two plots above show simulations only.

## Compare appeared leaves with field counts

The Seattle experiment also recorded leaf counts on plants in the field.
Load the observations for the **same** cultivar (Korean Mountain), planting
year (2014), and planting group (2) used in [Run a Season](@ref garlic-first-run).
In the field table, planting is day 1; in the model it is day 0. Subtract
one day before pairing the observations with the saved model output.

```@example leaves
observed = Garlic.Examples.AoB.loaddata(:KM, 2014, 2)
observed.DAP .-= 1u"d"
@assert length(observed.DAP) == 22 && allunique(observed.DAP) && all(in(season.DAP), observed.DAP) # hide
p = visualize(observed, season, :leaves => :leaves_appeared;
    index = :DAP,
    xlab = "Observed leaves per plant",
    ylab = "Simulated leaves per plant",
)
Cropbox.writeimage("assets/leaf-count-comparison.svg", p) # hide
nothing # hide
```

![Observed mean leaf count and simulated leaf count at the 22 Seattle sampling dates, plotted against the line of agreement](assets/leaf-count-comparison.svg)

Each point is one sampling date. When the field mean is between three and
seven leaves, the points lie below the diagonal: fewer tips have appeared on
the simulated plant. Later both counts approach ten. The field mean can be
fractional; the simulated plant has whole leaves. This is a comparison with
the same experiment, not an independent validation.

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

For the rates behind the counts and the length of each leaf rank, continue
to [Inside Leaf Development](@ref garlic-leaf-development). To change a leaf
trait, see [Configure a Run](@ref garlic-config); to follow assimilated carbon,
see [Bulb Dry Mass](@ref garlic-bulb).
