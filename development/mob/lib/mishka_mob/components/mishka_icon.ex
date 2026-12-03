defmodule MishkaMob.Components.MishkaIcon do
  @moduledoc """
  A headless icon: one glyph from the app's icon font, at a size and colour.

  An icon in Mob is a character. The app ships a symbol face (Material Symbols
  or its own subset), a node is a `Text` whose string is the glyph's name and
  whose `font` is that face — and the number of screens that spell those four
  props out by hand is the number of screens with an icon on them.

  So this is the character with the four props it takes, defaulting to the
  body ink and the size a row uses. It draws no button and no hit area: a
  tappable glyph is `MishkaActionIcon`, which is a target with an icon in it,
  and a control that looked like this but answered taps would be one more
  thing to remember to size to 44.

  ## Fonts

  Mob's Text reads `font`. The `font_family` prop here is a caller's name for
  the face and reaches the node as `font`; passing `font_family` straight to a
  Text is ignored by the renderer.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `icon` | string | `""` | The glyph. Children replace it. |
  | `size` | text token / number | `:lg` | Glyph size. |
  | `color` | color token / ARGB int | `:on_surface` | Ink. |
  | `font_family` | string | `"symbols"` | The icon face. |
  | `fill` | boolean | `false` | Adds `_filled` to the face name — the filled variant of the same family. |
  | `lines` | integer | `1` | A glyph is one line; kept for parity with `Text`. |
  | `id` | string | unset | Native testTag. |
  | `on_tap` | event tag | unset | For a glyph that is itself the control. |
  | `on_long_press` | event tag | unset | Long-press handler. |

  **Documentation:** https://mishka.tools/chelekom/docs/mob/icon
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc "Composite expander (`<MishkaIcon>`). Children override the glyph."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: icon(props, children)

  @doc """
  The icon node.

      icon(%{icon: "search", size: 18, color: :muted})
  """
  @spec icon(map() | keyword(), [map()]) :: map()
  def icon(props \\ %{}, children \\ []) do
    props = Map.new(props)

    case {children, Map.get(props, :icon)} do
      {[], glyph} when is_binary(glyph) and glyph != "" ->
        assigns = %{glyph: glyph}

        ~MOB(<Text text={@glyph} />)
        |> merge_props(
          %{}
          |> put_some(:text_size, Map.get(props, :size) || :lg)
          |> put_some(:text_color, Map.get(props, :color) || :on_surface)
          |> put_some(:font, face(props))
          |> put_some(:max_lines, Map.get(props, :lines) || 1)
          |> put_some(:id, Map.get(props, :id))
          |> put_some(:on_tap, Event.handler(Map.get(props, :on_tap)))
          |> put_some(:on_long_press, Event.handler(Map.get(props, :on_long_press)))
        )

      {[], _none} ->
        []

      {nodes, _glyph} ->
        %{type: :row, props: %{}, children: nodes}
    end
  end

  defp face(props) do
    base = Map.get(props, :font_family) || "symbols"
    if truthy?(Map.get(props, :fill, false)), do: base <> "_filled", else: base
  end

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  defp merge_props(node, extra) when map_size(extra) == 0, do: node
  defp merge_props(node, extra), do: %{node | props: Map.merge(node.props, extra)}

  defp truthy?(true), do: true
  defp truthy?("true"), do: true
  defp truthy?(1), do: true
  defp truthy?(_other), do: false
end
