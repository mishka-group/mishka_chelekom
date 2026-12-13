defmodule MishkaMob.Components.MishkaBackPillTest do
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.MishkaBackPill

  test "is a full-width row holding a hugging pill and a flexing spacer" do
    node = MishkaBackPill.back_pill(%{label: "Health", on_tap: :back})

    assert node.type == :row
    [pill, spacer] = node.children

    assert pill.type == :row
    assert pill.props.height == 44
    assert pill.props.corner_radius == 22
    assert pill.props.on_tap == {self(), :back}
    assert spacer.props.weight == 1.0

    assert text(node) =~ "Health"
    assert text(node) =~ "‹"
  end

  test "the row is inset 21 from the sides, 64 from the top" do
    node = MishkaBackPill.back_pill(%{label: "A"})

    assert node.props.padding_left == 21
    assert node.props.padding_top == 64
  end

  test "every value is a prop" do
    node =
      MishkaBackPill.back_pill(%{
        label: "A",
        glyph: "→",
        height: 38,
        corner_radius: 19,
        top: 48,
        edge: 12,
        label_size: 12
      })

    [pill | _] = node.children
    assert node.props.padding_top == 48
    assert node.props.padding_left == 12
    assert pill.props.height == 38
    assert text(node) =~ "→"
  end

  test "disabled wires no handler" do
    [pill | _] = MishkaBackPill.back_pill(%{label: "A", on_tap: :back, disabled: true}).children
    refute Map.has_key?(pill.props, :on_tap)
  end

  test "the gap separates the glyph from the label, 6 by default" do
    pill = fn props -> hd(MishkaBackPill.back_pill(Map.put(props, :label, "Health")).children) end

    assert pill.(%{}).props.gap == 6
    assert pill.(%{gap: 10}).props.gap == 10
  end
end
