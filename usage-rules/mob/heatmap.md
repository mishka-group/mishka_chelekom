# heatmap (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/heatmap

A grid of equal cells whose colour the caller owns. See [README](README.md) for the rules every Mob
component shares.

## Generate
`mix mishka.ui.gen.mob heatmap` → `lib/<app>/components/heatmap.ex`, tag `<Heatmap />`.
With `--module-prefix mishka_` it is `<MishkaHeatmap />`.

## What it renders

```
column
├── row   box, spacer, box, …   (`columns` cells)
├── spacer row_gap
└── row   …
```

## Example

```elixir
~MOB"""
<MishkaHeatmap id="month" cells={@days} columns={7} cell_size={16} corner_radius={3} />
"""

def handle_info({:tap, {:day, date}}, socket), do: {:noreply, open_day(socket, date)}
```

where a day is `%{color: :primary, tick: true, on_tap: {self(), {:day, date}}}`.

## Props

| Prop | Values | Default | Meaning |
|---|---|---|---|
| `cells` | list of maps or colours | `[]` | One per cell, in reading order. A map takes `color`, `tick`, `on_tap`, `id`. |
| `columns` | integer / `nil` | `nil` | Cells per row; `nil` puts them on one line. |
| `cell_size` | number | `12` | Width and height of a cell. |
| `gap` | number | `4` | Space between cells on a row. |
| `row_gap` | number | `gap` | Space between rows. |
| `corner_radius` | number | square | Corner rounding of a cell. |
| `tick_icon` | string, node or nodes | `"✓"` | What a ticked cell draws. |
| `tick_size` | number | `cell_size - 5` | Text size of a string `tick_icon`. |
| `tick_color` | color token / ARGB int | `:on_primary` | Colour of a string `tick_icon`. |
| `id` | string | unset | testTag of the grid. A cell is `<id>-<index>`, counted over the whole grid, unless it has its own `id`. |

## Three things to know

1. Mob has no wrap, so say `columns`; without it every cell stays on one line.
2. A cell with no `color` takes the platform default. Use `:transparent` for an empty place.
3. Only a cell with `on_tap` is tappable, and it is `cell_size` square: size it for a finger.

## Related

[bar_chart](bar_chart.md), [README](README.md)
