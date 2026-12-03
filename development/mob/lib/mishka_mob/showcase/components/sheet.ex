defmodule MishkaMob.Showcase.Components.Sheet do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaSheet`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :sheet,
      name: "Sheet",
      category: "Overlays",
      order: 12,
      description: "A bottom sheet: scrim, paper, close disc, scrolling body and a commit slot."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "A sheet",
        description:
          "The scrim, the paper with its 26pt top corners, the 36pt close disc and a centred " <>
            "title. The frame below is 420 tall so the sheet's bottom anchoring is visible; on a " <>
            "phone it fills the window.",
        code: ~S"""
        <MishkaSheet title="New goal" on_close={:close} commit={save}>
          <MishkaParagraph text="A goal says what to count and by when." />
        </MishkaSheet>
        """,
        render: fn _assigns ->
          body =
            MishkaMob.Components.MishkaParagraph.paragraph(%{
              text:
                "A goal says what to count and by when. Kati counts whether or not one is set."
            })

          commit =
            ~MOB"""
            <Box fill_width={true} height={48} corner_radius={24} background={:primary} align="center">
              <Text text="Save goal" text_color={:on_primary} font_weight={:bold} />
            </Box>
            """

          sheet =
            MishkaMob.Components.MishkaSheet.sheet(
              %{title: "New goal", commit: commit},
              [body]
            )

          assigns = %{sheet: sheet}

          ~MOB"""
          <Box width={360} height={420} corner_radius={20} clip={true}>
            {@sheet}
          </Box>
          """
        end
      },
      %Example{
        title: "A body taller than the window scrolls",
        description:
          "The body is inside a Scroll, so a sheet that fits looks untouched and a taller one " <>
            "keeps its commit reachable — the defect that cost a save button on a phone.",
        code: ~S"""
        <MishkaSheet title="A long sheet" commit={save}>…30 rows…</MishkaSheet>
        """,
        render: fn _assigns ->
          rows =
            for i <- 1..30 do
              ~MOB(<Text text={"Row #{i}"} text_size={:sm} text_color={:muted} />)
            end

          commit =
            ~MOB"""
            <Box fill_width={true} height={48} corner_radius={24} background={:primary} align="center">
              <Text text="Save" text_color={:on_primary} font_weight={:bold} />
            </Box>
            """

          sheet =
            MishkaMob.Components.MishkaSheet.sheet(%{title: "A long sheet", commit: commit}, rows)

          assigns = %{sheet: sheet}

          ~MOB"""
          <Box width={360} height={420} corner_radius={20} clip={true}>
            {@sheet}
          </Box>
          """
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "title", type: "string", default: "nil", description: "Header title."},
      %{
        name: "on_close",
        type: "event tag",
        default: "unset",
        description: "Close disc handler."
      },
      %{name: "commit", type: "node", default: "nil", description: "Drawn after the body."},
      %{name: "background", type: "token", default: ":surface", description: "The paper."},
      %{name: "scrim_color", type: "colour", default: "0x6B1A1917", description: "The veil."},
      %{
        name: "scroll",
        type: "boolean",
        default: "true",
        description: "Wrap the body in a Scroll."
      },
      %{
        name: "padding_top",
        type: "number",
        default: "40",
        description: "Clears the status bar."
      },
      %{name: "corner_radius", type: "number", default: "26", description: "Top corners."}
    ]
  end
end
