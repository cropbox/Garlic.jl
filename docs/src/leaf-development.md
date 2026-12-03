# [Inside Leaf Development](@id garlic-leaf-development)

A clove can contain several leaf primordia before any tip breaks the soil
surface. The model therefore asks three different questions: how many leaves
have **started**, how many tips **can be seen**, and how long the blade at
each position can grow. Follow one plant from the [Seattle example](@ref garlic-first-run)
to see how those quantities are related.

## From a primordium to a visible tip

Run the plant once. `simulate!` advances this particular instance, so we can
read its hourly phenology now and inspect its individual leaves at the end.

```@example leafdev
using Cropbox, Garlic

config = Garlic.Examples.AoB.KM_2014_P2_SR0
plant = instance(Garlic.Model; config)
hourly = simulate!(plant;
    base = :phenology,
    target = [:DAP, :leaves_initiated, :leaves_appeared, :T, :β => "BF.ΔT"],
    stop = "calendar.count",
    verbose = false, # hide
);
nothing # hide
```

Take one record per day after planting. The gap between the staircases
counts leaves that have been initiated but whose tips have not yet appeared.

```@example leafdev
daily = unique(hourly[hourly.DAP .> 0u"d", :], :DAP)
p = visualize(daily, :DAP, [:leaves_initiated, :leaves_appeared];
    kind = :step,
    ylab = "Leaves per plant",
)
Cropbox.writeimage("assets/leaf-initiation-appearance.svg", p) # hide
@assert first(daily.leaves_initiated) == 6 && first(daily.leaves_appeared) == 0 # hide
@assert all(hourly.leaves_appeared .<= hourly.leaves_initiated) # hide
@assert last(daily.leaves_initiated) == last(daily.leaves_appeared) == 10 # hide
nothing # hide
```

![Initiated and visible leaves by day after planting; the counts start apart and both reach ten](assets/leaf-initiation-appearance.svg)

- **In storage.** `LeafInitiation` starts with the number of primordia at
  harvest (`ILN`). Storage adds whole leaves: maximum initiation rate
  (`LIR_max`) × temperature response at the storage temperature × storage
  days (`SD`), rounded down. Here four at harvest plus two during storage
  give six at planting. None of those six has to be visible yet.
- **After planting.** Between planting and floral initiation, the plant
  continues to initiate leaves at `LIR_max` times the field temperature
  response. It accumulates fractions at each hourly update; the reported
  count goes up when another whole primordium is reached.
- **After emergence.** The sprout contributes the first visible tip.
  `LeafAppearance` accumulates progress toward subsequent tips in `LTA`
  while the appeared count is below the initiated count. The plant produces
  ranked nodal units after germination. A leaf's `appeared` flag turns on
  when the visible count reaches its rank.

## How temperature sets the pace

`BF.ΔT` is a **dimensionless multiplier**, not a temperature difference
or a count of growing degree days. The curve below comes from the actual
hourly model output: sort by air temperature, not by time, to see the
response.

```@example leafdev
bytemp = sort(unique(hourly, :T), :T)
p = visualize(bytemp, :T, :β;
    kind = :line,
    legend = false,
    xlab = "Air temperature",
    ylab = "Relative development rate",
)
Cropbox.writeimage("assets/leaf-temperature-response.svg", p) # hide
nothing # hide
```

![Development rate multiplier rises toward the optimum and declines at warmer temperatures sampled in Seattle](assets/leaf-temperature-response.svg)

With the default shape parameter, the multiplier between the base (``T_n``)
and ceiling (``T_x``) is

```math
B(T) =
\left(\frac{T-T_n}{T_o-T_n}\right)^{(T_o-T_n)/(T_x-T_o)}
\frac{T_x-T}{T_x-T_o}.
```

It is zero at or outside those bounds and one at the optimum (``T_o``).
In this configuration the three temperatures are 0, 22.28 and 34.23 °C;
the hottest recorded hour is below the ceiling. At the optimum, initiation
proceeds at `LIR_max`; when the multiplier is one-half, the same hour
contributes half as much progress. The storage calculation uses the same
shape at the storage temperature, not the hourly field temperature.

### [From appearance rate to visible tips](@id garlic-appearance-flow)

Appearance has its own maximum rate. `LTAR_max0` depends on storage
duration through a sigmoid. As tips appear, `LTAR_max` moves from that
initial value toward half of `LTARa_max` at the generic leaf count. These
variables are in tips per day, not days per tip. During appearance, multiply
`LTAR_max` by ``B(T)`` to get the current rate. Rounding happens **after
accumulation**, not on each hourly rate.

```@example leafdev
g = visualize(Garlic.LeafAppearance, [:LTA, :leaves_appeared]; kind = :flow, depth = 0)
Cropbox.writeimage("assets/leaf-appearance-flow.svg", g) # hide
nothing # hide
```

[![Within one update, stored progress and the sprout give the visible count; the current rate is saved for the next update](assets/leaf-appearance-flow.svg)](assets/leaf-appearance-flow.svg)

Open the diagram to zoom in and read the rows from top to bottom. The count
uses accumulated progress (`LTA`) plus the sprout (`ILTA`). The rate saved
for the next update depends on temperature, the current maximum rate and
whether tips are still appearing. The arrows describe one model update,
not the order of events over the season.

## Why are some blades longer than others?

Leaf rank is the position on the shoot, starting at one. `LeafLengthTracker`
uses the same beta **shape**, but its input is **rank, not air temperature**.
The reference count ``N`` is the greater of the potential leaf count and the
generic count. The rank response starts at zero, peaks at ``0.88N`` and returns
to zero at ``1.64N``. That upper bound shapes the curve; it does not cause
the plant to produce more leaves. Multiplying the rank response by
`maximum_length` gives each blade's `potential_length`. In this cultivar
the longest-leaf scale is set by `LM_min`.

```@example leafdev
leaves = [node.leaf for node in plant.nodal_units']
rank = [leaf.rank' for leaf in leaves]
potential = [leaf.potential_length' for leaf in leaves]
actual = [leaf.length' for leaf in leaves]

p = visualize(rank, potential;
    kind = :line,
    name = "Potential",
    xlab = "Leaf rank",
    ylab = "Blade length",
)
visualize!(p, rank, actual; name = "End of season")
Cropbox.writeimage("assets/leaf-length-by-rank.svg", p) # hide
@assert rank == 1:10 && argmax(potential) == argmax(actual) == 9 # hide
nothing # hide
```

![Potential blade length by leaf rank, with final simulated lengths shown as points; rank nine is longest](assets/leaf-length-by-rank.svg)

Here ``N=10``, giving a peak at rank 8.8 on the continuous curve. Of the ten
actual ranks, leaf 9 is longest (about 65 cm). The points nearly coincide
with the potential lengths in this run. They are **simulated lengths**, not
field measurements or a probability distribution of lengths.

**How does a blade reach its length?** Once a leaf appears, its elongation
age advances by ``B(T)\,\Delta t`` while it is growing. The elongation-rate
curve (`beta_growth`) acts on that **physiological age**: it starts at zero,
peaks at `LER_max` halfway through the growth duration (`GD`), then falls
to zero. In the current implementation ``D=1.5\,L_p/v_{\max}``, with potential
length ``L_p`` and maximum elongation rate ``v_{\max}``. Cold injury can
reduce the realized rate; `length` accumulates that rate over physiological
time. So rank sets a **length scale**, whereas temperature determines **how
fast the leaf moves along its growth curve**.

The longest blade in this run illustrates that last distinction. Ask the
leaf's own `beta_growth` function for its **potential** rate at different
ages; this is not a series of measured or daily realized rates.

```@example leafdev
blade = leaves[argmax(potential)]
duration = blade.GD'
age = collect(range(0u"d", duration; length = 51))
rate = [blade.beta_growth(a, duration, blade.LER_max') for a in age]

p = visualize(age, rate;
    kind = :line,
    legend = false,
    xlab = "Physiological age",
    ylab = "Potential elongation rate",
)
Cropbox.writeimage("assets/leaf-elongation-rate.svg", p) # hide
@assert iszero(first(rate)) && iszero(last(rate)) # hide
@assert isapprox(maximum(rate), blade.LER_max') && isapprox(age[argmax(rate)], duration / 2) # hide
nothing # hide
```

![Potential elongation of the rank-nine blade starts at zero, peaks halfway through its growth duration and returns to zero](assets/leaf-elongation-rate.svg)

[Hsiao et al. (2019)](@ref garlic-hsiao-2019) describe the leaf model and
its field evaluation. To see how changing the reference length affects the
whole canopy, continue to [Configure a Run](@ref garlic-config).
