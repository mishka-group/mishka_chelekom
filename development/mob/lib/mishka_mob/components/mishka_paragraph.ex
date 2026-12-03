defmodule MishkaMob.Components.MishkaParagraph do
  @moduledoc """
  A headless paragraph: one block of body text with its typography as props.

  Screens write the same body copy over and over — 13pt, 1.55 leading, muted
  or surface ink, capped at two or three lines — and the numbers drift between
  pages. This is that block: a `Text` whose size, colour, weight, leading,
  tracking, alignment and line cap are props with sensible defaults, and a
  `font_family` that is left to the app unless one paragraph differs.

  ## Rich text is not possible here, and that is a platform fact

  A paragraph with **inline** emphasis (*a bold clause in the middle of a
  sentence*) would need styled spans inside one text layout. Mob's `Text`
  takes a single string, size and colour — there is no annotated-string node
  on either platform — so a component cannot draw it. The honest shape is what
  this component offers: one style per paragraph, and a caller that needs
  emphasis ends the paragraph before it and starts another. Kati's
  `Kati.UI.rich_text/1` flattens its runs for the same reason.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `text` | string | `nil` | The paragraph. Children replace it. |
  | `size` | text token / number | `:sm` | Text size. |
  | `color` | color token / ARGB int | `:on_surface` | Ink. |
  | `weight` | `:medium` `:semibold` / `nil` | unset | Weight. |
  | `leading` | number | `1.5` | Line-height multiplier. |
  | `tracking` | number (em) | unset | Letter spacing. |
  | `align` | `:start` `:center` / … | unset | Alignment, when the box is wider. |
  | `lines` | integer | unset | Caps the paragraph; unset wraps freely. |
  | `font_family` | string | unset | Face, when the app's default is not it. |
  | `id` | string | unset | Native testTag. |

  **Documentation:** https://mishka.tools/chelekom/docs/mob/paragraph
  """

  import Mob.Sigil

  @doc "Composite expander (`<MishkaParagraph>`). Children replace the text."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: paragraph(props, children)

  @doc """
  The paragraph node.

      paragraph(%{text: "Kati counts meals from a plan.", color: :muted, leading: 1.55})
  """
  @spec paragraph(map() | keyword(), [map()]) :: map()
  def paragraph(props \\ %{}, children \\ []) do
    props = Map.new(props)

    case {children, Map.get(props, :text)} do
      {[], text} when is_binary(text) and text != "" ->
        assigns = %{text: text}

        ~MOB"<Text text={@text} />"
        |> merge_props(
          %{}
          |> put_some(:text_size, Map.get(props, :size) || :sm)
          |> put_some(:text_color, Map.get(props, :color) || :on_surface)
          |> put_some(:font_weight, Map.get(props, :weight))
          |> put_some(:line_height, Map.get(props, :leading) || 1.5)
          |> put_some(:letter_spacing, Map.get(props, :tracking))
          |> put_some(:text_align, Map.get(props, :align))
          |> put_some(:max_lines, Map.get(props, :lines))
          |> put_some(:font_family, Map.get(props, :font_family))
          |> put_some(:id, Map.get(props, :id))
        )

      {[], _none} ->
        []

      {nodes, _text} ->
        %{type: :column, props: %{}, children: nodes}
    end
  end

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  defp merge_props(node, extra) when map_size(extra) == 0, do: node
  defp merge_props(node, extra), do: %{node | props: Map.merge(node.props, extra)}
end
