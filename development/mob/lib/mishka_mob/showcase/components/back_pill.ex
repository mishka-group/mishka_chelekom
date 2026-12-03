defmodule MishkaMob.Showcase.Components.BackPill do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaBackPill`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :back_pill,
      name: "Back Pill",
      category: "Navigation",
      order: 14,
      description: "The floating back control: a chevron and the name of where back goes."
    }
  end

  @impl true
  def examples do
    [
      %Example{
        title: "A back pill",
        description:
          "Sits 64pt from the top and 21 in from the sides, floats over the content and hugs " <>
            "its label. The chevron is a prop because a glyph does not mirror under RTL.",
        code: ~S"""
        <MishkaBackPill label="Health" on_tap={:back} />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaBackPill.back_pill(%{label: "Health", on_tap: :back})
        end
      },
      %Example{
        title: "Measured by props",
        description: "Height, radius, insets and type — the same pill at another size.",
        code: ~S"""
        <MishkaBackPill label="Library" height={38} corner_radius={19} label_size={12} top={48} />
        """,
        render: fn _assigns ->
          MishkaMob.Components.MishkaBackPill.back_pill(%{
            label: "Library",
            height: 38,
            corner_radius: 19,
            label_size: 12,
            top: 48
          })
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "label", type: "string", default: "nil", description: "Where back goes."},
      %{name: "on_tap", type: "event tag", default: "unset", description: "The pill's handler."},
      %{name: "glyph", type: "string", default: "\"‹\"", description: "The chevron."},
      %{name: "height", type: "number", default: "44", description: "Pill height."},
      %{name: "corner_radius", type: "number", default: "22", description: "Corners."},
      %{name: "top", type: "number", default: "64", description: "Distance from the top."},
      %{name: "edge", type: "number", default: "21", description: "Side inset."}
    ]
  end
end
