defmodule MishkaMob.Components.MishkaRating do
  @moduledoc """
  Native Mob port of Mishka Chelekom's **headless Rating** — a row of stars with
  a real half star.

  The web component is a radio group because it is selectable. This port draws
  the value it is given: the caller owns the rating, the store and the tap that
  writes it. A control is a separate concern, and Mob has no radio-group engine
  with half steps to borrow.

  ## Icons

  `icon` and `empty_icon` take a glyph string, a node, or a list of nodes. A
  string is drawn as a `Text` at `size` in `color` / `empty_color`; a node is
  used as given, so an app's own icon font or glyph node keeps its own type and
  the caller sizes it.

  The defaults are the text characters `"★"` and `"☆"`, so a rating renders
  without an icon set.

  ## A cell you can press twice

  A star is two targets on the web: the left half sets a half and the right
  half sets a whole. `tap_tags` is that row — two tags per cell, left then
  right, flattened across `count` cells — and each half is a transparent box
  laid over the glyph's half. The tags go through `MishkaMob.Components.Event`,
  so a bare atom arrives at the screen as `{:tap, tag}`.

  ## Cells hug their glyph

  Every cell is a Box with `fill_width: false` and **no width or height**, so
  it is exactly as big as what it holds. `size` is a text size, not a cell
  width: it is multiplied by the theme's `text_scale` and, on Android, is in sp,
  which grows with the system font scale. A cell a fixed `size` wide would cut
  the glyph at a large font scale; a hugging cell grows with it. No height
  either: a cell keeps its glyph's line box, so the row centres every star on
  the same line, the half star included.

  ## The half star is a clip, not a second glyph

  A half star is the empty glyph with the filled one stacked over it and cut in
  half by `clip_width: 0.5`. The filled glyph sits in an overlay Box that hugs
  it and carries the clip, and `clip_width` is a fraction of the overlay's own
  laid-out width, so the cut falls at the middle of the filled glyph's advance
  at any font scale. The half cell hugs the wider of the two and centres both
  (`align: "center"`; Compose's Box and mob's SwiftUI `ZStack` otherwise stack
  children top-start). `★` and `☆` come from the same font, so the centred
  glyphs coincide and the cut lands on the star's centre. Clipping the draw
  leaves measurement alone, so the pair occupies one star's line box and the
  row does not grow. `clip_width` keeps the leading half: the left in a
  left-to-right layout, the right in a right-to-left one, where the row runs
  the other way too.

  The cut needs mob 0.9.32 or later (it draws `clip_width`) and, on Android, a
  `MobBridge.kt` from mob_new 0.6.21 or later. On an older renderer the prop
  is ignored and a half star draws as a full one.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `value` | number | `0` | The rating, in stars — `3.5` is three and a half. |
  | `count` | integer | `5` | How many cells. `max` is accepted as the same prop. |
  | `size` | number | `22` | A string glyph's text size. Cells hug their glyph. |
  | `gap` | number | `2` | Space between cells. |
  | `icon` | string, node, or list of nodes | `"★"` | A full cell. |
  | `empty_icon` | string, node, or list of nodes | `"☆"` | An empty cell, and the outline under a half. |
  | `color` | color token / ARGB int | `:amber_500` | A string `icon`'s ink. |
  | `empty_color` | color token / ARGB int | `color` | A string `empty_icon`'s ink. |
  | `half` | boolean | `true` | Draw the half step when the value has one. |
  | `tap_tags` | list of atoms or `{pid, tag}` pairs | unset | One tag per half step, left then right. Makes each cell report `{:tap, tag}` — see "A cell you can press twice". |
  | `on_tap` | event tag | unset | The whole row one target, when a per-half tag is more than the caller needs. |
  | `id` | string | unset | Native testTag on the row. |

  Children are ignored; the row is data.

  **Documentation:** https://mishka.tools/chelekom/docs/mob/rating
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc """
  Composite expander (`<MishkaRating />`). Delegates to `rating/1`.
  """
  @spec expand(map(), [map()], map()) :: map()
  def expand(props, _children, _ctx), do: rating(props)

  @doc """
  The rating node.

      rating(value: 3.5, size: 22, gap: 2)
  """
  @spec rating(map() | keyword()) :: map()
  def rating(props \\ %{}) do
    props = Map.new(props)

    ~MOB"""
    <Row align="center">
      {cells(props)}
    </Row>
    """
    |> put(:id, Map.get(props, :id))
    |> put(:on_tap, Event.handler(Map.get(props, :on_tap)))
  end

  # Two transparent halves over one glyph: the left tag sets a half, the right
  # sets a whole. The row is exactly one glyph wide and tall, so it cannot
  # steal a neighbour's press.
  defp tappable(node, nil, _index, _size), do: node

  defp tappable(node, tags, index, size) do
    left = Event.handler(Enum.at(tags, index * 2 - 2))
    right = Event.handler(Enum.at(tags, index * 2 - 1))

    %{
      type: :box,
      props: %{fill_width: false},
      children: [
        node,
        %{
          type: :row,
          props: %{width: size, height: size},
          children: [
            %{type: :box, props: %{width: size / 2, height: size}, children: []}
            |> put(:on_tap, left),
            %{type: :box, props: %{width: size / 2, height: size}, children: []}
            |> put(:on_tap, right)
          ]
        }
      ]
    }
  end

  defp cells(props) do
    size = setting(props, :size, 22)
    color = setting(props, :color, :amber_500)
    empty_color = setting(props, :empty_color, color)
    gap = setting(props, :gap, 2)
    count = setting(props, :count, Map.get(props, :max) || 5)
    value = setting(props, :value, 0)
    full = trunc(value)
    half? = truthy?(Map.get(props, :half, true)) and value - full >= 0.5

    tags = Map.get(props, :tap_tags)

    if count > 0 do
      1..count
      |> Enum.map(
        &(&1
          |> cell(full, half?)
          |> star(props, size, color, empty_color)
          |> tappable(tags, &1, size))
      )
      |> Enum.intersperse(gap_node(gap))
    else
      []
    end
  end

  defp setting(props, key, default), do: Map.get(props, key) || default

  defp cell(index, full, _half?) when index <= full, do: :full
  defp cell(index, full, true) when index == full + 1, do: :half
  defp cell(_index, _full, _half?), do: :empty

  defp star(:full, props, size, color, _empty_color) do
    cell_box(%{}, glyph(Map.get(props, :icon) || "★", size, color))
  end

  defp star(:empty, props, size, _color, empty_color) do
    cell_box(%{}, glyph(Map.get(props, :empty_icon) || "☆", size, empty_color))
  end

  defp star(:half, props, size, color, empty_color) do
    empty = glyph(Map.get(props, :empty_icon) || "☆", size, empty_color)
    filled = cell_box(%{clip_width: 0.5}, glyph(Map.get(props, :icon) || "★", size, color))

    cell_box(%{}, List.wrap(empty) ++ [filled])
  end

  # A box that hugs its content (no width or height) and centres it. See "Cells
  # hug their glyph" and "The half star is a clip, not a second glyph".
  defp cell_box(extra, children) do
    %{
      type: :box,
      props: Map.merge(%{fill_width: false, align: "center"}, extra),
      children: List.wrap(children)
    }
  end

  defp glyph(icon, size, color) when is_binary(icon) do
    ~MOB(<Text text={icon} text_size={size} text_color={color} />)
  end

  defp glyph(nodes, _size, _color), do: nodes

  defp gap_node(gap), do: %{type: :box, props: %{width: gap, height: 1}, children: []}

  defp truthy?(nil), do: false
  defp truthy?(false), do: false
  defp truthy?(_value), do: true

  defp put(node, _key, nil), do: node
  defp put(node, key, value), do: %{node | props: Map.put(node.props, key, value)}
end
