defmodule MishkaMob.Showcase.Components.Paragraph do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaParagraph`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :paragraph,
      name: "Paragraph",
      category: "Typography",
      order: 11,
      description: "One block of body text — size, colour, leading and line cap as props."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "A body paragraph",
        description: "A small paragraph with the design's 1.5 leading.",
        code: ~S"""
        <MishkaParagraph text="Kati counts meals from a plan. Start one with its daily target, and today, the week and the shopping list fill in from it." />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaParagraph.paragraph(%{
            text:
              "Kati counts meals from a plan. Start one with its daily target, and today, the week and the shopping list fill in from it."
          })
        end
      },
      %Example{
        title: "Muted, capped, with looser leading",
        description:
          "A secondary paragraph that may not grow past two lines — the shape a row's explanation takes.",
        code: ~S"""
        <MishkaParagraph
          text="Ticks, ratings and reviews — your shelves stay."
          color={:muted}
          leading={1.55}
          lines={2}
        />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaParagraph.paragraph(%{
            text: "Ticks, ratings and reviews — your shelves stay.",
            color: :muted,
            leading: 1.55,
            lines: 2
          })
        end
      },
      %Example{
        title: "No inline emphasis — by the platform",
        description:
          "Mob's Text takes one string and one style, so emphasis is a second paragraph, not a bold clause inside the first. This is two: a body line and a semibold one under it.",
        code: ~S"""
        <MishkaParagraph text="React with a rating" />
        <MishkaParagraph text="Only you see it" weight={:semibold} color={:on_surface} />
        """,
        render: fn _assigns ->
          a =
            MishkaMob.Components.MishkaParagraph.paragraph(%{
              text: "React with a rating",
              color: :muted
            })

          b =
            MishkaMob.Components.MishkaParagraph.paragraph(%{
              text: "Only you see it",
              weight: :semibold,
              color: :on_surface
            })

          assigns = %{a: a, b: b}

          ~MOB"""
          <Column fill_width={true}>
            {@a}
            <Spacer size={6} />
            {@b}
          </Column>
          """
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "text", type: "string", default: "nil", description: "The paragraph."},
      %{name: "size", type: "token / number", default: ":sm", description: "Text size."},
      %{name: "color", type: "token", default: ":on_surface", description: "Ink."},
      %{name: "leading", type: "number", default: "1.5", description: "Line-height multiplier."},
      %{name: "lines", type: "integer", default: "unset", description: "Caps the paragraph."},
      %{name: "align", type: "atom", default: "unset", description: "Alignment in a wider box."}
    ]
  end
end
