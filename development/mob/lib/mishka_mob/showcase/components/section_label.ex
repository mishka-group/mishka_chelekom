defmodule MishkaMob.Showcase.Components.SectionLabel do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaSectionLabel`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :section_label,
      name: "Section Label",
      category: "Typography",
      order: 9,
      description: "A short rule, a small label and an optional trailing control."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "A section label",
        description:
          "A 13×2 rule, nine points of air and a mono label in caps. The rule takes " <>
            "its colour from the caller — a section that has not happened yet is " <>
            "not the accent.",
        code: ~S"""
        <MishkaSectionLabel
          label="Recently watched"
          uppercase={true}
          dash_color={:primary}
          text_size={11}
          font_weight={:semibold}
          letter_spacing={0.16}
          color={:muted}
        />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaSectionLabel.section_label(%{
            label: "Recently watched",
            uppercase: true,
            dash_color: :primary,
            text_size: 11,
            font_weight: :semibold,
            letter_spacing: 0.16,
            color: :muted
          })
        end
      },
      %Example{
        title: "With a trailing control and a tail",
        description:
          "The trailing slot sits at the far end on a full-width row and can carry a " <>
            "tap of its own — *See all*. `tail` is the space the label leaves before " <>
            "its section starts.",
        code: ~S"""
        <MishkaSectionLabel
          label="Coming up"
          uppercase={true}
          dash_color={:muted}
          trailing="See all"
          trailing_tap={:see_all}
          trailing_size={:sm}
          trailing_color={:muted}
          tail={12}
        />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaSectionLabel.section_label(%{
            label: "Coming up",
            uppercase: true,
            dash_color: :muted,
            trailing: "See all",
            trailing_size: :sm,
            trailing_color: :muted,
            tail: 12
          })
        end
      },
      %Example{
        title: "No rule, no caps",
        description:
          "For a script that has no case, `uppercase` stays off: upcasing Arabic " <>
            "or Hebrew is a silent no-op, so the label is drawn as written. The " <>
            "rule can be dropped the same way with `dash={false}`.",
        code: ~S"""
        <MishkaSectionLabel label="الأقسام" dash={false} text_size={11} color={:muted} />
        """,
        render: fn _assigns ->
          ar =
            MishkaMob.Components.MishkaSectionLabel.section_label(%{
              label: "الأقسام",
              dash: false,
              text_size: 11,
              color: :muted
            })

          en =
            MishkaMob.Components.MishkaSectionLabel.section_label(%{
              label: "sections",
              dash: false,
              text_size: 11,
              color: :muted
            })

          assigns = %{ar: ar, en: en}

          ~MOB"""
          <Column fill_width={true}>
            {@ar}
            <Spacer size={10} />
            {@en}
          </Column>
          """
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "label", type: "string", default: "nil", description: "The label."},
      %{name: "dash", type: "boolean", default: "true", description: "Draw the short rule."},
      %{name: "dash_color", type: "token", default: "unset", description: "Rule colour."},
      %{name: "uppercase", type: "boolean", default: "false", description: "Upcase the label."},
      %{name: "text_size", type: "token / number", default: "unset", description: "Label size."},
      %{
        name: "letter_spacing",
        type: "number",
        default: "unset",
        description: "Label tracking (em)."
      },
      %{
        name: "trailing",
        type: "node / string",
        default: "nil",
        description: "Trailing control."
      },
      %{
        name: "trailing_tap",
        type: "event tag",
        default: "unset",
        description: "Makes a string trailing tappable."
      },
      %{name: "tail", type: "number", default: "0", description: "Space under the row."}
    ]
  end
end
