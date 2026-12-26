defmodule MishkaMob.Components.MishkaSectionLabel do
  @moduledoc """
  A headless section label: a short rule, a small label, an optional trailing
  control, and the space under it.

  It is the line a screen puts above a group — *Recently watched*, *Coming
  up*, *Your week* — and every product draws it slightly differently by hand:
  a 13×2 rule, nine points of air, a mono 10.5pt label in caps, a *See all* at
  the far end. Written once per page, the gaps drift by two points and the rule
  changes colour without anybody deciding it should.

  So the structure is here and the styling is a good default rather than a
  decision: called with a label alone it draws the rule, sets the label small,
  semibold, tracked and muted, and every one of those is a prop — a caller
  that needs another look passes it rather than rebuilding the row.

  ## Case is a locale question, not a style one

  `uppercase: true` upcases the label — and an app in a script without case
  (Arabic, Hebrew, Hindi) must not call it, because upcasing is a silent
  no-op there that reads as a section label set in the same weight as its
  body. The prop exists because the caller knows which script the app is in;
  this component cannot.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `label` | string | `nil` | The label. Children replace it. |
  | `dash` | boolean | `true` | Draw the short rule before the label. |
  | `dash_width` | number | `13` | Rule width. |
  | `dash_height` | number | `2` | Rule height. |
  | `dash_radius` | number | `1` | Rule corner radius. |
  | `dash_color` | color token / ARGB int | `:primary` | Rule colour. |
  | `gap` | number | `9` | Space between the rule and the label. |
  | `text_size` | text token / number | `:xs` | Label size. |
  | `font_weight` | `:medium` `:semibold` `:bold` / `nil` | `:semibold` | Label weight. |
  | `letter_spacing` | number (em) | `0.16` | Label tracking. |
  | `color` | color token / ARGB int | `:muted` | Label colour. |
  | `font_family` | string | unset | Label face. |
  | `uppercase` | boolean | `false` | Upcase the label. |
  | `max_lines` | integer | `1` | Caps the label. |
  | `trailing` | node, list or string | `nil` | Trailing control. A string is drawn as `Text`. |
  | `trailing_tap` | event tag | unset | Makes a string `trailing` tappable. |
  | `trailing_size` | text token / number | `:sm` | A string `trailing`'s size. |
  | `trailing_color` | color token / ARGB int | `:muted` | A string `trailing`'s colour. |
  | `tail` | number | `0` | Space drawn under the row. |
  | `padding_left` / `padding_right` | spacing token / number | unset | Row insets. |
  | `id` | string | unset | Native testTag on the label. |
  | `on_tap` | event tag | unset | Makes the whole row one target. |

  **Documentation:** https://mishka.tools/chelekom/docs/mob/section-label
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc "Composite expander (`<MishkaSectionLabel>`). Children replace the label."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: section_label(props, children)

  @doc """
  The label node.

      section_label(%{label: "Recently watched", uppercase: true, dash_color: :primary,
                      trailing: "See all", trailing_tap: :see_all})
  """
  @spec section_label(map() | keyword(), [map()]) :: map()
  def section_label(props \\ %{}, children \\ []) do
    props = Map.new(props)

    assigns = %{
      dash: dash(props),
      label: label_node(props, children),
      trailing: trailing_node(props)
    }

    ~MOB"""
    <Column fill_width={true}>
      <Row fill_width={true} align="center">
        {@dash}
        {@label}
        <Spacer weight={1.0} />
        {@trailing}
      </Row>
      {tail(Map.get(props, :tail))}
    </Column>
    """
    |> merge_props(row_props(props))
  end

  # ── Slots ─────────────────────────────────────────────────────────────────

  defp dash(props) do
    if truthy?(Map.get(props, :dash, true)) do
      assigns = %{
        width: Map.get(props, :dash_width) || 13,
        height: Map.get(props, :dash_height) || 2,
        radius: Map.get(props, :dash_radius) || 1,
        color: Map.get(props, :dash_color) || :primary,
        gap: Map.get(props, :gap) || 9
      }

      bar =
        ~MOB"<Box width={@width} height={@height} corner_radius={@radius} background={@color} />"

      air = ~MOB"<Spacer size={@gap} />"
      [bar, air]
    else
      []
    end
  end

  defp label_node(_props, children) when children != [], do: children

  defp label_node(props, []) do
    case Map.get(props, :label) do
      label when is_binary(label) and label != "" ->
        assigns = %{
          label:
            if(truthy?(Map.get(props, :uppercase, false)), do: String.upcase(label), else: label)
        }

        ~MOB"<Text text={@label} />"
        |> merge_props(
          %{}
          |> put_some(:text_size, prop(props, :text_size, :xs))
          |> put_some(:font_weight, prop(props, :font_weight, :semibold))
          |> put_some(:letter_spacing, prop(props, :letter_spacing, 0.16))
          |> put_some(:text_color, prop(props, :color, :muted))
          |> put_some(:font, Map.get(props, :font_family))
          |> put_some(:max_lines, prop(props, :max_lines, 1))
        )

      _none ->
        []
    end
  end

  defp trailing_node(props) do
    case Map.get(props, :trailing) do
      nil ->
        []

      "" ->
        []

      text when is_binary(text) ->
        assigns = %{text: text}

        ~MOB"<Text text={@text} />"
        |> merge_props(
          %{}
          |> put_some(:text_size, Map.get(props, :trailing_size) || :sm)
          |> put_some(:text_color, Map.get(props, :trailing_color) || :muted)
          |> put_some(:max_lines, 1)
          |> put_some(:on_tap, Event.handler(Map.get(props, :trailing_tap)))
        )

      node ->
        List.wrap(node)
    end
  end

  defp tail(nil), do: []
  defp tail(0), do: []

  defp tail(size) do
    assigns = %{size: size}
    ~MOB"<Spacer size={@size} />"
  end

  # Row-level props, omitted when unset — see `MishkaListRow`'s note on why a
  # `nil` on the node is not the same as a prop nobody named.
  defp row_props(props) do
    %{}
    |> put_some(:padding_left, Map.get(props, :padding_left))
    |> put_some(:padding_right, Map.get(props, :padding_right))
    |> put_some(:on_tap, Event.handler(Map.get(props, :on_tap)))
    |> put_some(:id, Map.get(props, :id))
  end

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  defp merge_props(node, extra) when map_size(extra) == 0, do: node
  defp merge_props(node, extra), do: %{node | props: Map.merge(node.props, extra)}

  defp truthy?(true), do: true
  defp truthy?("true"), do: true
  defp truthy?(1), do: true
  defp truthy?(_other), do: false

  defp prop(props, key, default), do: Map.get(props, key) || default
end
