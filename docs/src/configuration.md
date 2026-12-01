# [Configure a Run](@id garlic-config)

Start with a working season and change only the inputs that answer your
question. A cultivar trait changes how the plant develops. A planting date is
a management decision. Weather is a sequence of measurements. All three
can be supplied through `config`, but they mean different things.

## Change one trait

To ask how leaf size affects the canopy, change the reference length of the
longest leaf, leaving weather, planting and other traits as before:

```@example configure
using Cropbox, Garlic
import Dates

base = Garlic.Examples.AoB.KM_2014_P2_SR0
trait = @config Garlic.Leaf => :minimum_length_of_longest_leaf => 80
config = @config base + trait
config[:Leaf][:minimum_length_of_longest_leaf]
```

The number is interpreted in the unit declared by `Garlic.Leaf` (cm). Use
the system type when available so Cropbox checks the name and unit as it
constructs the change. Use the same spelling of the key as the base
configuration when overriding it. The later entry replaces the earlier one
without modifying `base`; 80 cm is a trial input, not a recommended value.

```@example configure
trial = simulate(Garlic.Model;
    config,
    stop = "calendar.count",
    snap = s -> Dates.hour(s.calendar.time') == 12,
    target = [:DAP, :green_leaf_area],
);
maximum(trial.green_leaf_area)
```

Compare this peak green area per plant with
`maximum(season.green_leaf_area)` from the [original run](@ref garlic-first-run).
`target` selects what to record; it does not remove other processes from
the simulation.

## Which system owns the setting?

| System | Setting (short name / alias) | What it controls |
|:--|:--|:--|
| `Garlic.Phenology` | `planting_date`, `emergence_date` | Local dates and times. An explicit emergence date prescribes emergence; `nothing` leaves it to the modeled process. Check both when changing planting. |
| `Garlic.Phenology` | `SD` / `storage_days` | Preplant storage duration (d); affects leaf development, not the length of the weather file. |
| `Garlic.Leaf` | `LM_min` / `minimum_length_of_longest_leaf` | Reference length for the longest leaf (cm), not the current length of every leaf. |
| `Garlic.Leaf` | `LER_max` / `maximum_elongation_rate` | Maximum elongation rate at optimal temperature (cm/d), not the realized daily rate. |
| `Garlic.Leaf` | `SG` / `stay_green` | Dimensionless duration multiplier used to determine when a mature leaf starts aging. |
| `Garlic.Carbon` | `pt` / `partitioning_table` | Allocation fractions. Rows are developmental phases; columns are root, leaf, sheath, scape and bulb, in that order. See [Bulb Dry Mass](@ref garlic-bulb). |
| `Garlic.Plant` | `PD0` / `initial_planting_density` | Initial plants per m². Current density is used when converting from one plant to a ground area. |

For the complete declared settings of a component, run
`parameters(Garlic.Leaf; alias = true)`. Use `look(Garlic.Leaf, :LM_min)` to
inspect one declaration. A type's declared defaults are not necessarily the
overrides in a packaged cultivar.

## Supply hourly weather

Here is how the package reads the file behind the Seattle scenario. It also
works as a small template for your own station file:

```@example configure
zone = tz"America/Los_Angeles"
weather = Garlic.loadwea(Garlic.datapath("CUH/2014.wea"), zone)
first(weather, 2)[:, [:index, :Tair, :RH, :Wind, :SolRad]]
```

Provide the local calendar year (`year`), day of year (`jday`, starting at 1)
and local hour (`time`). The weather drivers read `Tair` (°C), `RH` (%),
`Wind` (m/s) and `SolRad` (W/m²). Keep the hourly records in time order.
In a zone with daylight saving time, keep both occurrences of a repeated
autumn hour: the reader distinguishes them in the zoned `index`.

```@example configure
station = @config Garlic.Weather => :store => weather
site_config = @config base + station
nothing # hide
```

When using a different site or year, also set `Calendar.init` and
`Calendar.last` within the new weather coverage, the location used by the
sun model, and the appropriate planting and emergence settings. Replacing
the weather table alone does not change those settings. For comparing
planting dates and working with observations, see the
[Garlic workshop](https://github.com/cropbox/cropbox-workshop-2025/blob/main/02-Garlic.ipynb).
