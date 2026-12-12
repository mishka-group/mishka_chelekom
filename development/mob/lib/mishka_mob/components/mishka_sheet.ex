defmodule MishkaMob.Components.MishkaSheet do
  @moduledoc """
  A headless bottom sheet: the scrim, the paper, a header with a close disc and
  a centred title, a scrolling body and a slot for the sheet's one commit.

  Every sheet in a product is this shape, and every one of them was being
  rebuilt: the full-screen scrim, the paper panel anchored to the bottom with a
  26pt top radius, the 36pt close disc with the title centred against a hole of
  the same width, the column's insets — and, on a phone, the bug that a column
  taller than the window loses its tail silently. That last one is the reason
  the body scrolls here: `Scroll` reports `min(content, available)`, so a sheet
  that fits looks exactly as it did, and the one that does not keeps its commit
  reachable.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `title` | string | `nil` | The header title. |
  | `on_close` | event tag | unset | The close disc's handler. Omitted, the disc stays but wires nothing. |
  | `commit` | node | `nil` | Drawn after the body, inside the sheet. |
  | `background` | color token / ARGB int | `:surface` | The paper. |
  | `scrim_color` | color token / ARGB int | `0x6B1A1917` | The veil over the page. |
  | `corner_radius` | radius token / number | `26` | The paper's top corners. |
  | `padding_left` / `padding_right` | spacing token / number | `21` | Body insets. |
  | `padding_top` | number | `40` | Top inset, clearing the phone's status bar. |
  | `padding_bottom` | number | `34` | Bottom inset, clearing the nav bar. |
  | `close_size` | number | `36` | The close disc's edge. |
  | `close` | node | `nil` | Replaces the built close disc — for an app whose glyph face is not the root's. |
  | `close_icon` | string | `"✕"` | The built disc's glyph. |
  | `close_background` | color token / ARGB int | `:surface_raised` | The built disc's fill. |
  | `title_size` | text token / number | `:base` | Header title size. |
  | `title_weight` | `:semibold` `:bold` | `:bold` | Header title weight. |
  | `font_family` | string | unset | The header's face, when the app sets none. |
  | `scroll` | boolean | `true` | Wrap the body in a `Scroll`. Off for a body that scrolls itself. |
  | `id` | string | unset | Native testTag on the root. |
  | `screen` | string | unset | Accessibility id for a device test's screen wait. |

  Children are the body. A `commit` node is drawn after them, inside the
  sheet's column, so it travels with the content on a short sheet and scrolls
  with it on a long one.

  **Documentation:** https://mishka.tools/chelekom/docs/mob/sheet
  """

  import Mob.Sigil

  alias MishkaMob.Components.MishkaCloseButton

  @doc "Composite expander (`<MishkaSheet>`). Children are the body."
  @spec expand(map(), [map()], _ctx :: map()) :: map()
  def expand(props, children, _ctx), do: sheet(props, children)

  @doc """
  The sheet node.

      sheet(%{title: "New goal", on_close: :close, commit: save_pill}, body)
  """
  @spec sheet(map() | keyword(), [map()]) :: map()
  def sheet(props \\ %{}, body \\ []) do
    props = Map.new(props)

    assigns = %{
      scrim: Map.get(props, :scrim_color) || 0x6B1A1917,
      background: Map.get(props, :background) || :surface,
      radius: Map.get(props, :corner_radius) || 26,
      padding_left: Map.get(props, :padding_left) || 21,
      padding_right: Map.get(props, :padding_right) || 21,
      padding_top: Map.get(props, :padding_top) || 40,
      padding_bottom: Map.get(props, :padding_bottom) || 34,
      header: header(props),
      paper: paper(props, body, Map.get(props, :commit))
    }

    ~MOB"""
    <Box fill_width={true} fill_height={true} background={:background}>
      <Box fill_width={true} fill_height={true} background={@scrim} />
      <Box fill_width={true} fill_height={true} align="bottom">
        <Box fill_width={true} height={40} background={@background} />
        {@paper}
      </Box>
    </Box>
    """
    |> merge_props(root_props(props))
  end

  # ── Header ────────────────────────────────────────────────────────────────

  defp header(props) do
    close =
      Map.get(props, :close) ||
        MishkaCloseButton.close_button(%{
          size: Map.get(props, :close_size) || 36,
          icon: Map.get(props, :close_icon) || "✕",
          variant: :filled,
          background: Map.get(props, :close_background) || :surface_raised,
          on_tap: Map.get(props, :on_close)
        })

    assigns = %{title: Map.get(props, :title) || ""}

    # `weight` on a Text is a dead prop: type weight is `font_weight` in both
    # bridges, and iOS has no layout weight at all. The title takes the middle
    # of the row from a Box, which is where a weight is read.
    title =
      ~MOB(<Text text={@title} text_align="center" max_lines={1} />)
      |> merge_props(
        %{}
        |> put_some(:text_size, Map.get(props, :title_size) || :base)
        |> put_some(:font_weight, Map.get(props, :title_weight) || :bold)
        |> put_some(:font, Map.get(props, :font_family))
        |> put_some(:text_color, :on_surface)
      )

    assigns = %{close: close, title: title}

    ~MOB"""
    <Column fill_width={true}>
      <Row fill_width={true} align="center">
        {@close}
        <Box weight={1.0}>
          {@title}
        </Box>
        <Box width={36} height={36} />
      </Row>
      <Spacer size={20} />
    </Column>
    """
  end

  # ── Body ──────────────────────────────────────────────────────────────────

  # The paper column, and the Scroll around it when the sheet scrolls. A Scroll
  # reports `min(content, available)`, so a sheet that fits is untouched and a
  # taller one keeps its tail — see the moduledoc.
  defp paper(props, body, commit) do
    assigns = %{
      background: Map.get(props, :background) || :surface,
      radius: Map.get(props, :corner_radius) || 26,
      padding_left: Map.get(props, :padding_left) || 21,
      padding_right: Map.get(props, :padding_right) || 21,
      padding_top: Map.get(props, :padding_top) || 40,
      padding_bottom: Map.get(props, :padding_bottom) || 34,
      header: header(props),
      body: body ++ List.wrap(commit)
    }

    column = ~MOB"""
    <Column
      fill_width={true}
      background={@background}
      corner_radius={@radius}
      padding_left={@padding_left}
      padding_right={@padding_right}
      padding_top={@padding_top}
      padding_bottom={@padding_bottom}
    >
      {@header}
      {@body}
    </Column>
    """

    if truthy?(Map.get(props, :scroll, true)) do
      %{type: :scroll, props: %{}, children: [column]}
    else
      column
    end
  end

  defp root_props(props) do
    %{}
    |> put_some(:id, Map.get(props, :id))
    |> put_some(:accessibility_id, Map.get(props, :screen))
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
