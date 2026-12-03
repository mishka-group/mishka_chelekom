defmodule MishkaMob.Components.MishkaParagraphTest do
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.MishkaParagraph

  test "is a Text with the design's paragraph defaults" do
    node = MishkaParagraph.paragraph(%{text: "Hello"})

    assert node.type == :text
    assert node.props.text == "Hello"
    assert node.props.text_size == :sm
    assert node.props.text_color == :on_surface
    assert node.props.line_height == 1.5
    refute Map.has_key?(node.props, :max_lines)
    refute Map.has_key?(node.props, :font_family)
  end

  test "every value is a prop" do
    node =
      MishkaParagraph.paragraph(%{
        text: "A",
        size: 13,
        color: :muted,
        weight: :semibold,
        leading: 1.55,
        tracking: 0.1,
        align: :center,
        lines: 2,
        font_family: "mono"
      })

    for {key, value} <- [
          text_size: 13,
          text_color: :muted,
          font_weight: :semibold,
          line_height: 1.55,
          letter_spacing: 0.1,
          text_align: :center,
          max_lines: 2,
          font: "mono"
        ] do
      assert node.props[key] == value
    end
  end

  test "the face reaches the node as Mob's `font`" do
    node = MishkaParagraph.paragraph(%{text: "A", font_family: "mono"})
    assert node.props.font == "mono"
    refute Map.has_key?(node.props, :font_family)
  end

  test "children replace the text" do
    node =
      MishkaParagraph.paragraph(%{text: "ignored"}, [
        %{type: :text, props: %{text: "kid"}, children: []}
      ])

    assert node.children != []
  end
end
