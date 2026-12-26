defmodule MishkaMob.Components.MishkaBackPill do
  @moduledoc """
  The floating back control: a pill with a chevron and the name of the place
  the reader came from.

  It is the first control on every pushed page, and every one of them restates
  the same geometry — a 44pt pill at a 22pt radius sitting 64pt down and 21pt
  in, a 17pt chevron, six points of air, a 13.5pt semibold label. Restated, the
  numbers drift and the pill quietly changes size on one page.

  ## Which way the chevron points is the caller's

  A glyph does not mirror under a right-to-left layout — mob rotates the row,
  not the character — so a pill in an Arabic app that names the back arrow
  would point at the edge the reader did not come from. `glyph` is therefore a
  prop, and a right-to-left app passes its own forward chevron.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `label` | string | `nil` | Where back goes. Children replace it. |
  | `on_tap` | event tag | unset | The pill's handler. |
  | `glyph` | string | `"‹"` | The chevron character. |
  | `icon_size` | text token / number | `17` | Chevron size. |
  | `icon_font` | string | unset | Chevron face, when the app's is not it. |
  | `label_size` | text token / number | `13.5` | Label size. |
  | `label_weight` | `:medium` `:semibold` `:bold` | `:semibold` | Label weight. |
  | `label_color` | color token / ARGB int | `:on_surface` | Label ink. |
  | `label_tracking` | number (em) | `-0.01` | Label tracking. |
  | `height` | number | `44` | Pill height. |
  | `corner_radius` | radius token / number | `22` | Pill corners. |
  | `background` | color token / ARGB int | `:surface_raised` | Pill fill. |
  | `shadow` | shadow spec string | unset | Pill lift. |
  | `padding_left` / `padding_right` | number | `13` / `16` | Inside the pill. |
  | `top` | number | `64` | Distance from the screen's top. |
  | `edge` | number | `21` | Inset from the sides. |
  | `gap` | number | `6` | Space between chevron and label. |
  | `disabled` | boolean | `false` | Wires no handler. |
  | `id` | string | unset | Native testTag. |

  **Documentation:** https://mishka.tools/chelekom/docs/mob/back-pill
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc "Composite expander (`<MishkaBackPill>`). Children replace the label."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: back_pill(props, children)

  @doc """
  The floating row.

      back_pill(%{label: "Health", on_tap: :back})
  """
  @spec back_pill(map() | keyword(), [map()]) :: map()
  def back_pill(props \\ %{}, children \\ []) do
    props = Map.new(props)
    disabled? = truthy?(Map.get(props, :disabled, false))

    assigns = %{glyph: prop(props, :glyph, "‹")}

    glyph =
      ~MOB(<Text text={@glyph} />)
      |> merge_props(
        %{}
        |> put_some(:text_size, prop(props, :icon_size, 17))
        |> put_some(:font, Map.get(props, :icon_font))
        |> put_some(:max_lines, 1)
      )

    label =
      case {children, Map.get(props, :label)} do
        {[], text} when is_binary(text) and text != "" ->
          assigns = %{label: text}

          ~MOB(<Text text={@label} />)
          |> merge_props(
            %{}
            |> put_some(:text_size, prop(props, :label_size, 13.5))
            |> put_some(:font_weight, prop(props, :label_weight, :semibold))
            |> put_some(:letter_spacing, Map.get(props, :label_tracking))
            |> put_some(:text_color, prop(props, :label_color, :on_surface))
            |> put_some(:max_lines, 1)
          )

        {[], _none} ->
          []

        {nodes, _text} ->
          nodes
      end

    # A Row and not a Box: a Box without a numeric width fills its parent, and
    # a full-width pill paints over whatever trailer the screen draws.
    assigns = %{
      top: prop(props, :top, 64),
      edge: prop(props, :edge, 21),
      height: prop(props, :height, 44),
      radius: prop(props, :corner_radius, 22),
      background: prop(props, :background, :surface_raised),
      shadow: Map.get(props, :shadow),
      padding_left: prop(props, :padding_left, 13),
      padding_right: prop(props, :padding_right, 16),
      gap: prop(props, :gap, 6),
      glyph: glyph,
      label: label,
      tap: if(disabled?, do: nil, else: Event.handler(Map.get(props, :on_tap)))
    }

    ~MOB"""
    <Row fill_width={true} padding_left={@edge} padding_right={@edge} padding_top={@top}>
      <Row
        height={@height}
        background={@background}
        corner_radius={@radius}
        shadow={@shadow}
        padding_left={@padding_left}
        padding_right={@padding_right}
        gap={@gap}
        align="center"
        on_tap={@tap}
      >
        {@glyph}
        {@label}
      </Row>
      <Spacer weight={1.0} />
    </Row>
    """
    |> merge_props(row_props(props))
    |> scrub()
  end

  # A `nil` inside `{@tap}` still lands as a prop, and a nil `on_tap` is a
  # handle with nothing behind it — the row renders and cannot be pressed.
  defp scrub(nil), do: nil

  defp scrub(node) when is_map(node) do
    props = for {key, value} <- node.props, not is_nil(value), into: %{}, do: {key, value}
    children = Enum.map(node.children, &scrub/1)
    %{node | props: props, children: children}
  end

  defp scrub(other), do: other

  defp row_props(props) do
    %{}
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
