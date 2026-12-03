defmodule MishkaMob.Components.MishkaIconTest do
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.MishkaIcon

  test "is a Text glyph on the symbol face with the body ink" do
    node = MishkaIcon.icon(%{icon: "search"})

    assert node.type == :text
    assert node.props.text == "search"
    assert node.props.font == "symbols"
    assert node.props.text_color == :on_surface
    assert node.props.text_size == :lg
    assert node.props.max_lines == 1
  end

  test "fill picks the filled family" do
    assert MishkaIcon.icon(%{icon: "star", fill: true}).props.font == "symbols_filled"
  end

  test "size, colour, face and tap are props" do
    node =
      MishkaIcon.icon(%{icon: "x", size: 18, color: :muted, font_family: "mono", on_tap: :go})

    assert node.props.text_size == 18
    assert node.props.text_color == :muted
    assert node.props.font == "mono"
    assert node.props.on_tap == {self(), :go}
  end

  test "an empty glyph draws nothing" do
    assert MishkaIcon.icon(%{}) == []
  end
end
