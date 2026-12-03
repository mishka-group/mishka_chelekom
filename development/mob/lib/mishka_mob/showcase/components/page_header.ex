defmodule MishkaMob.Showcase.Components.PageHeader do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaPageHeader`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :page_header,
      name: "Page Header",
      category: "Typography",
      order: 10,
      description: "A display title, a mono line under it and an optional trailing control."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "A page title",
        description:
          "A semibold display title and the small mono line that names the section. " <>
            "The title is capped so 235% Dynamic Type grows it without wrapping mid-word.",
        code: ~S"""
        <MishkaPageHeader title="Health" subtitle="TODAY" />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaPageHeader.page_header(%{
            title: "Health",
            subtitle: "TODAY"
          })
        end
      },
      %Example{
        title: "With a trailing control",
        description:
          "The trailing slot sits beside the title block — a disc, a pill, an action. " <>
            "The title keeps the space it needs.",
        code: ~S"""
        <MishkaPageHeader title="Settings" subtitle="YOUR KATI" trailing={disc} />

        disc = ~MOB\"\"\"
        <Box width={38} height={38} corner_radius={19} background={:surface_raised} align="center">
          <Text text="?" text_color={:muted} />
        </Box>
        \"\"\"
        """,
        render: fn _assigns ->
          disc = ~MOB"""
          <Box width={38} height={38} corner_radius={19} background={:surface_raised} align="center">
            <Text text="?" text_color={:muted} />
          </Box>
          """

          MishkaMob.Components.MishkaPageHeader.page_header(%{
            title: "Settings",
            subtitle: "YOUR KATI",
            trailing: disc
          })
        end
      },
      %Example{
        title: "Every value is a prop",
        description:
          "Sizes, weights, colours and the gap — a caller that needs another look " <>
            "passes it rather than rebuilding the two lines.",
        code: ~S"""
        <MishkaPageHeader
          title="Recently watched"
          subtitle="7 FILMS · 12 EPISODES"
          title_size={24}
          subtitle_color={:primary}
          gap={8}
        />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaPageHeader.page_header(%{
            title: "Recently watched",
            subtitle: "7 FILMS · 12 EPISODES",
            title_size: 24,
            subtitle_color: :primary,
            gap: 8
          })
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "title", type: "string", default: "nil", description: "The display title."},
      %{name: "subtitle", type: "string", default: "nil", description: "The mono line under it."},
      %{name: "title_size", type: "token / number", default: ":xl", description: "Title size."},
      %{name: "title_weight", type: "atom", default: ":bold", description: "Title weight."},
      %{
        name: "max_font_scale",
        type: "number / :none",
        default: "1.6",
        description: "Dynamic Type cap."
      },
      %{
        name: "subtitle_font",
        type: "string",
        default: "unset",
        description: "Mono face, when the app sets none."
      },
      %{name: "gap", type: "number", default: "5", description: "Space between the two lines."},
      %{name: "trailing", type: "node", default: "nil", description: "Control beside the title."}
    ]
  end
end
