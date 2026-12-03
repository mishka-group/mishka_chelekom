defmodule MishkaMob.Components.MishkaPageHeader do
  @moduledoc """
  A headless page header: a display title with a small mono line under it, and
  an optional trailing control.

  Every screen that opens a section writes the same two lines by hand — a 28pt
  bold title and a mono label under it naming the section the page belongs to
  — and the spacer between them, and the cap on how far the title may grow
  with the system font size. Restated per page, those drift: one screen sets 28
  and another 27, one keeps the mono line at 11 and another at 10.5.

  So the pair is here and the numbers are props. Called with a title alone it
  draws the design's own header; every value below is overridable, and the
  mono line only exists when `subtitle` does — a header with no second line
  leaves no gap for one.

  ## Why the title is capped

  `max_font_scale` is not an aesthetic: at Android's 235% Dynamic Type a 28sp
  display title wants more width than a phone column has and wraps
  mid-word. The header caps the *scale* (not the size) so the title still
  grows with the reader's setting, just not past the point where it stops
  fitting. `max_font_scale: :none` lifts the cap.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `title` | string | `nil` | The display title. Children replace it. |
  | `subtitle` | string | `nil` | The mono line under it. |
  | `title_size` | text token / number | `:xl` | Title size. |
  | `title_weight` | `:semibold` `:bold` / `nil` | `:bold` | Title weight. |
  | `title_color` | color token / ARGB int | `:on_surface` | Title colour. |
  | `title_lines` | integer | `2` | Caps the title. |
  | `title_tracking` | number (em) | `-0.03` | Title letter spacing. |
  | `max_font_scale` | number / `:none` | `1.6` | Cap on Dynamic Type scaling. |
  | `subtitle_size` | text token / number | `:sm` | Mono line size. |
  | `subtitle_color` | color token / ARGB int | `:muted` | Mono line colour. |
  | `subtitle_font` | string | unset | Mono line face; the app sets its own at the root. |
  | `subtitle_tracking` | number (em) | unset | Mono line tracking. |
  | `subtitle_lines` | integer | `1` | Caps the mono line. |
  | `gap` | number | `5` | Space between the title and the mono line. |
  | `trailing` | node or list | `nil` | Drawn at the row's far end, beside the title block. |
  | `padding_left` / `padding_right` | spacing token / number | unset | Row insets. |
  | `id` | string | unset | Native testTag on the title. |

  **Documentation:** https://mishka.tools/chelekom/docs/mob/page-header
  """

  import Mob.Sigil

  @doc "Composite expander (`<MishkaPageHeader>`). Children replace the title."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: page_header(props, children)

  @doc """
  The header node.

      page_header(%{title: "Health", subtitle: "TODAY"})
  """
  @spec page_header(map() | keyword(), [map()]) :: map()
  def page_header(props \\ %{}, children \\ []) do
    props = Map.new(props)

    assigns = %{
      title: title(props, children),
      subtitle: subtitle(props),
      gap: Map.get(props, :gap) || 5,
      trailing: List.wrap(Map.get(props, :trailing))
    }

    ~MOB"""
    <Row fill_width={true} align="center">
      <Column fill_width={true} weight={1.0}>
        {@title}
        {@subtitle}
      </Column>
      {@trailing}
    </Row>
    """
    |> merge_props(row_props(props))
  end

  defp title(_props, children) when children != [], do: children

  defp title(props, []) do
    case Map.get(props, :title) do
      title when is_binary(title) and title != "" ->
        assigns = %{title: title}

        ~MOB"<Text text={@title} />"
        |> merge_props(
          %{}
          |> put_some(:text_size, Map.get(props, :title_size) || :xl)
          |> put_some(:font_weight, Map.get(props, :title_weight) || :bold)
          |> put_some(:text_color, Map.get(props, :title_color) || :on_surface)
          |> put_some(:max_lines, Map.get(props, :title_lines) || 2)
          |> put_some(:letter_spacing, tracking(Map.get(props, :title_tracking, -0.03)))
          |> put_some(:max_font_scale, cap(Map.get(props, :max_font_scale, 1.6)))
          |> put_some(:id, Map.get(props, :id))
        )

      _none ->
        []
    end
  end

  defp subtitle(props) do
    case Map.get(props, :subtitle) do
      text when is_binary(text) and text != "" ->
        assigns = %{text: text, gap: Map.get(props, :gap) || 5}

        text_node =
          ~MOB"<Text text={@text} />"
          |> merge_props(
            %{}
            |> put_some(:text_size, Map.get(props, :subtitle_size) || :sm)
            |> put_some(:text_color, Map.get(props, :subtitle_color) || :muted)
            |> put_some(:font_family, Map.get(props, :subtitle_font))
            |> put_some(:letter_spacing, Map.get(props, :subtitle_tracking))
            |> put_some(:max_lines, Map.get(props, :subtitle_lines) || 1)
          )

        [~MOB"<Spacer size={@gap} />", text_node]

      _none ->
        []
    end
  end

  defp row_props(props) do
    %{}
    |> put_some(:padding_left, Map.get(props, :padding_left))
    |> put_some(:padding_right, Map.get(props, :padding_right))
  end

  # A number, or nil for "the app's face decides". The caller resolves a
  # locale's tracking (`Kati.Locale.tracking/1` is Kati's) and passes it.
  defp tracking(nil), do: nil
  defp tracking(value), do: value

  defp cap(:none), do: nil
  defp cap(value), do: value

  defp put_some(map, _key, nil), do: map
  defp put_some(map, key, value), do: Map.put(map, key, value)

  defp merge_props(node, extra) when map_size(extra) == 0, do: node
  defp merge_props(node, extra), do: %{node | props: Map.merge(node.props, extra)}
end
