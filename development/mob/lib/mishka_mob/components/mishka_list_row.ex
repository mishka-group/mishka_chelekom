defmodule MishkaMob.Components.MishkaListRow do
  @moduledoc """
  A headless list row: an optional mark, a title, a second line, and an
  optional trailing control.

  `MishkaListItem` gives a row three slots and leaves every word to the caller.
  That is right for a timeline or an episode row, and it is also the shape a
  settings screen rebuilds by hand on every page — an icon in a tile, a bold
  title, a muted line under it, a chevron or a switch at the end — because
  writing two `Text` nodes and the spacer between them four hundred times is
  how one product ends up with four slightly different settings rows.

  So this is the same row with the words as props. Called with just a title it
  already looks like a row in this design — a semibold title, a muted second
  line, the theme's own sizes and colours — and every one of those is a prop,
  so a caller that needs another look passes it rather than rewriting the row.

  ## Leading: a node or a glyph

  `leading` takes a node — an avatar, a badge, a themed icon tile — and wins
  over `icon`. `icon` is a glyph string, drawn as a `Text` at `icon_size`,
  because a Material Symbol *is* a character: the app supplies the icon font at
  its root (`icon_font` names it per row when one row differs).

  A row with no leading slot starts with the title; no gap is left behind. The
  same is true at the end: `trailing` absent means the body reaches the row's
  edge.

  ## What it does not draw

  No background and no rule. Put rows in `MishkaCard` for a grouped list and
  between them `MishkaSeparator` for the hairline, exactly as
  `MishkaListItem`'s own docs say. A component that painted its own card could
  not be one row of a card holding eight.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `title` | string | `nil` | The bold line. Children, when given, replace title and sub both. |
  | `sub` | string | `nil` | The second line under the title. |
  | `title_size` | text token / number | `:base` | Title size. |
  | `title_weight` | `:medium` `:semibold` `:bold` / `nil` | `:semibold` | Title weight. |
  | `title_color` | color token / ARGB int | `:on_surface` | Title colour. |
  | `title_lines` | integer | `1` | Caps the title. |
  | `sub_size` | text token / number | `:sm` | Second line size. |
  | `sub_color` | color token / ARGB int | `:muted` | Second line colour. |
  | `sub_lines` | integer | `1` | Caps the second line. |
  | `text_gap` | number | `3` | Space between title and second line. Omitted with no second line. |
  | `leading` | node or list | `nil` | Leading slot; wins over `icon`. |
  | `icon` | glyph string | `nil` | Leading glyph. |
  | `icon_size` | text token / number | `:lg` | Glyph size. |
  | `icon_color` | color token / ARGB int | `:on_surface` | Glyph colour. |
  | `icon_font` | string | unset | Icon font family for the glyph, when the root sets none. |
  | `gap` | number | `13` | Space between the leading slot and the text. |
  | `trailing` | node, list or string | `nil` | Trailing control. A string is drawn as `Text`. |
  | `trailing_size` | text token / number | `:lg` | A string `trailing`'s size. |
  | `trailing_color` | color token / ARGB int | `:muted` | A string `trailing`'s colour. |
  | `trailing_gap` | number | `12` | Space between the text and the trailing slot. |
  | `padding` | spacing token / number | unset | All four sides. |
  | `padding_top` / `padding_right` / `padding_bottom` / `padding_left` | spacing token / number | unset | One edge. |
  | `align` | `:center`, `:leading`, `:trailing` | `:center` | Cross-axis alignment. |
  | `fill_width` | boolean | `true` | Span the parent. |
  | `disabled` | boolean | `false` | Wires no handler; leaves the look to the caller. |
  | `on_tap` | event tag | unset | Makes the row one target. |
  | `on_long_press` | event tag | unset | Long-press handler, where the platform has one. |
  | `id` | string | unset | Native testTag on the row. |

  ## Events

  `on_tap` and `on_long_press` accept a bare tag (`:open_settings`) or a
  `{pid, tag}` pair; `MishkaMob.Components.Event` widens the bare form to the
  shape the renderer registers, so a row tapped on a device actually reaches
  the screen. A disabled row carries no handler at all, rather than one that
  fires and checks a flag.

  **Documentation:** https://mishka.tools/chelekom/docs/mob/list-row
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc "Composite expander (`<MishkaListRow>`). Children replace title and sub."
  @spec expand(map(), [map()], map()) :: map()
  def expand(props, children, _ctx), do: list_row(props, children)

  @doc """
  The row node.

      list_row(%{title: "Settings", sub: "Account, appearance, data", icon: "settings",
                 trailing: chevron, on_tap: :open_settings})
  """
  @spec list_row(map() | keyword(), [map()]) :: map()
  def list_row(props \\ %{}, children \\ []) do
    props = Map.new(props)
    disabled? = truthy?(Map.get(props, :disabled, false))
    leading = leading(props)
    trailing = trailing(props)

    children =
      leading ++
        spacer(leading, Map.get(props, :gap) || 13) ++
        [body(props, children)] ++
        spacer(trailing, Map.get(props, :trailing_gap) || 12) ++ trailing

    assigns = %{children: children}

    ~MOB"""
    <Row fill_width={true} align={Map.get(props, :align) || :center}>
      {@children}
    </Row>
    """
    |> merge_props(row_props(props, disabled?))
  end

  # ── The three slots ───────────────────────────────────────────────────────

  defp leading(props) do
    case List.wrap(Map.get(props, :leading)) do
      [] -> glyph(Map.get(props, :icon), props)
      node -> node
    end
  end

  defp glyph(nil, _props), do: []
  defp glyph("", _props), do: []

  defp glyph(icon, props) when is_binary(icon) do
    assigns = %{
      icon: icon,
      size: Map.get(props, :icon_size) || :lg,
      color: Map.get(props, :icon_color) || :on_surface,
      font: Map.get(props, :icon_font)
    }

    [maybe_props(~MOB"<Text text={@icon} max_lines={1} />", text_props(assigns))]
  end

  # Text props are left off the node unless asked for: a `nil` that reaches the
  # renderer is a value (no family, no colour), not an absent prop.
  defp text_props(map) do
    %{}
    |> put_some(:text_size, Map.get(map, :size))
    |> put_some(:text_color, Map.get(map, :color))
    |> put_some(:font, Map.get(map, :font))
  end

  defp body(_props, children) when children != [] do
    %{type: :column, props: %{weight: 1.0}, children: children}
  end

  defp body(props, []) do
    title =
      text_node(Map.get(props, :title), %{
        size: prop(props, :title_size, :base),
        weight: prop(props, :title_weight, :semibold),
        color: prop(props, :title_color, :on_surface),
        lines: prop(props, :title_lines, 1)
      })

    sub =
      case text_node(Map.get(props, :sub), %{
             size: prop(props, :sub_size, :sm),
             weight: nil,
             color: prop(props, :sub_color, :muted),
             lines: prop(props, :sub_lines, 1)
           }) do
        [] ->
          []

        node ->
          assigns = %{gap: prop(props, :text_gap, 3), node: node}
          [~MOB"<Spacer size={@gap} />", node]
      end

    assigns = %{title: title, sub: sub}

    ~MOB"""
    <Column fill_width={true} weight={1.0}>
      {@title}
      {@sub}
    </Column>
    """
  end

  # One line of text, or nothing. Every property that is unset stays off the
  # node — a `nil` that reaches the renderer is a value.
  defp text_node(label, %{size: size, weight: weight, color: color, lines: lines}) do
    if label in [nil, ""] do
      []
    else
      assigns = %{label: label}

      ~MOB"<Text text={@label} />"
      |> maybe_props(%{
        text_size: size,
        font_weight: weight,
        text_color: color
      })
      |> maybe_props(%{max_lines: lines})
    end
  end

  defp trailing(props) do
    case Map.get(props, :trailing) do
      nil -> []
      "" -> []
      node when is_binary(node) -> [trailing_text(node, props)]
      node -> List.wrap(node)
    end
  end

  defp trailing_text(label, props) do
    assigns = %{
      label: label,
      size: Map.get(props, :trailing_size) || :lg,
      color: Map.get(props, :trailing_color) || :muted
    }

    maybe_props(~MOB"<Text text={@label} max_lines={1} />", text_props(assigns))
  end

  # ── Props on the row ──────────────────────────────────────────────────────

  defp row_props(props, disabled?) do
    %{}
    |> put_some(:padding_top, Map.get(props, :padding_top, 12))
    |> put_some(:padding_bottom, Map.get(props, :padding_bottom, 12))
    |> put_some(:fill_width, Map.get(props, :fill_width, true))
    |> put_some(:align, Map.get(props, :align) || :center)
    |> put_some(:padding, Map.get(props, :padding))
    |> put_some(:padding_top, Map.get(props, :padding_top))
    |> put_some(:padding_right, Map.get(props, :padding_right))
    |> put_some(:padding_bottom, Map.get(props, :padding_bottom))
    |> put_some(:padding_left, Map.get(props, :padding_left))
    |> put_some(:on_tap, handler(Map.get(props, :on_tap), disabled?))
    |> put_some(:on_long_press, handler(Map.get(props, :on_long_press), disabled?))
    |> put_some(:id, Map.get(props, :id))
  end

  defp handler(_tag, true), do: nil
  defp handler(tag, false), do: Event.handler(tag)

  defp spacer([], _gap), do: []

  # A zero gap is no gap. `<Spacer size={0} />` is not nothing to the
  # renderer: a spacer with no positive size gets `weight: 1` from
  # `mobChildWeight`, so a zero gap beside the weighted text column took half
  # the row and squeezed the body. Kati's book-detail *Follow* row showed it —
  # "Follow John Siddique" truncated with half the row empty, because
  # `SettingsList.row/4` passes `trailing_gap: 0`.
  defp spacer(_slot, gap) when is_number(gap) and gap <= 0, do: []

  defp spacer(_slot, gap) do
    assigns = %{gap: gap}
    [~MOB"<Spacer size={@gap} />"]
  end

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  # Unset values stay OFF the node: a `nil` that reaches the renderer is a
  # value the platform acts on, which is a different row from one that never
  # named the prop.
  defp maybe_props(node, extra) do
    extra = for {key, value} <- extra, not is_nil(value), into: %{}, do: {key, value}
    merge_props(node, extra)
  end

  defp merge_props(node, extra) when map_size(extra) == 0, do: node
  defp merge_props(node, extra), do: %{node | props: Map.merge(node.props, extra)}

  defp truthy?(true), do: true
  defp truthy?("true"), do: true
  defp truthy?(1), do: true
  defp truthy?(_other), do: false

  defp prop(props, key, default), do: Map.get(props, key) || default
end
