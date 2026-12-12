defmodule MishkaMob.Components.MishkaSheetTest do
  use Mob.ScreenCase, async: false

  import Mob.Sigil

  alias MishkaMob.Components.MishkaSheet

  test "is a scrim over the page, and a bottom-anchored paper with a header" do
    node = MishkaSheet.sheet(%{title: "New goal"}, [~MOB(<Text text="body" />)])

    assert node.type == :box
    assert text(node) =~ "✕"
    assert text(node) =~ "New goal"
    assert text(node) =~ "body"
  end

  test "the close disc wires the handler it is given" do
    node = MishkaSheet.sheet(%{title: "A", on_close: :dismiss})
    assert inspect(node) =~ ":dismiss"
  end

  test "the header's face reaches the node as Mob's `font`" do
    node = MishkaSheet.sheet(%{title: "Titled", font_family: "mono"})
    title = Enum.find(find_all(node, :text), &(&1.props[:text] == "Titled"))

    assert title.props.font == "mono"
    refute Map.has_key?(title.props, :font_family)
  end

  test "the body sits inside a Scroll so a tall sheet keeps its tail" do
    node = MishkaSheet.sheet(%{title: "A"}, [~MOB(<Text text="x" />)])
    assert Enum.any?(find_all(node, :scroll), fn _ -> true end)
  end

  test "scroll: false puts the paper in the sheet directly" do
    node = MishkaSheet.sheet(%{title: "A", scroll: false}, [~MOB(<Text text="x" />)])
    assert find_all(node, :scroll) == []
  end

  test "the built close disc is filled, so its background paints" do
    node = MishkaSheet.sheet(%{title: "A", close_background: :primary})

    assert Enum.any?(find_all(node, :box), &(&1.props[:background] == :primary))
  end
end
