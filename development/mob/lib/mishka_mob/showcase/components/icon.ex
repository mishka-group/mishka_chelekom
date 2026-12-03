defmodule MishkaMob.Showcase.Components.Icon do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaIcon`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :icon,
      name: "Icon",
      category: "Data display",
      order: 13,
      description: "One glyph from the app's icon font, at a size and colour."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "An icon",
        description:
          "A glyph from the app's symbol face. The gallery ships no icon font, so the live " <>
            "preview below uses emoji glyphs; the code is the call an app makes.",
        code: ~S"""
        <MishkaIcon icon="search" size={20} color={:muted} />
        <MishkaIcon icon="settings" size={24} color={:on_surface} />
        <MishkaIcon icon="star" size={18} color={:primary} fill={true} />
        """,
        render: fn _assigns ->
          a = MishkaMob.Components.MishkaIcon.icon(%{icon: "🔍", size: 20, color: :muted})
          b = MishkaMob.Components.MishkaIcon.icon(%{icon: "⚙️", size: 24, color: :on_surface})
          c = MishkaMob.Components.MishkaIcon.icon(%{icon: "⭐", size: 18, color: :primary})
          assigns = %{a: a, b: b, c: c}

          ~MOB"""
          <Row align="center">
            {@a}
            <Spacer size={16} />
            {@b}
            <Spacer size={16} />
            {@c}
          </Row>
          """
        end
      },
      %Example{
        title: "A glyph that is the control",
        description: "`on_tap` wires the glyph itself when the icon is the whole target.",
        code: ~S"""
        <MishkaIcon icon="close" size={20} on_tap={:dismiss} />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaIcon.icon(%{icon: "✕", size: 20, on_tap: :dismiss})
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "icon", type: "string", default: "\"\"", description: "The glyph."},
      %{name: "size", type: "token / number", default: ":lg", description: "Glyph size."},
      %{name: "color", type: "token", default: ":on_surface", description: "Ink."},
      %{name: "font_family", type: "string", default: "\"symbols\"", description: "Icon face."},
      %{name: "fill", type: "boolean", default: "false", description: "Filled family variant."},
      %{name: "on_tap", type: "event tag", default: "unset", description: "Glyph as control."}
    ]
  end
end
