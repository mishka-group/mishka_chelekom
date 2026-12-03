defmodule MishkaMob.Components.MishkaPageHeaderTest do
  # async: false — Mob.ScreenCase starts the globally-named `Mob.State`.
  use Mob.ScreenCase, async: false

  import Mob.Sigil

  alias MishkaMob.Components.MishkaPageHeader

  describe "structure" do
    test "is a row: a column holding the two lines, and the trailing slot" do
      node = MishkaPageHeader.page_header(%{title: "Health", subtitle: "TODAY"})

      assert node.type == :row
      column = Enum.find(node.children, &(&1.type == :column))
      assert column.props.weight == 1.0

      assert text(node) =~ "Health"
      assert text(node) =~ "TODAY"
    end

    test "a header with no subtitle leaves no gap behind" do
      node = MishkaPageHeader.page_header(%{title: "Health"})

      assert text(node) == "Health"
      refute Enum.any?(find_all(node, :spacer), &(&1.props[:size] == 5))
    end

    test "the trailing node sits beside the title block" do
      dot = ~MOB(<Box width={10} height={10} />)
      node = MishkaPageHeader.page_header(%{title: "A", trailing: dot})

      assert Enum.any?(node.children, &(&1.type == :box))
    end
  end

  describe "fonts" do
    test "the subtitle's face reaches the node as Mob's `font`" do
      node = MishkaPageHeader.page_header(%{title: "A", subtitle: "B", subtitle_font: "mono"})
      sub = Enum.find(find_all(node, :text), &(&1.props[:text] == "B"))

      assert sub.props.font == "mono"
      refute Map.has_key?(sub.props, :font_family)
    end
  end

  describe "defaults already look like a page header" do
    test "the title is the display size, bold, on the surface, capped" do
      node = MishkaPageHeader.page_header(%{title: "Plain"})
      title = Enum.find(find_all(node, :text), &(&1.props[:text] == "Plain"))

      assert title.props.text_size == :xl
      assert title.props.font_weight == :bold
      assert title.props.text_color == :on_surface
      assert title.props.max_font_scale == 1.6
      assert title.props.letter_spacing == -0.03
      assert title.props.max_lines == 2
    end

    test "the subtitle is small and muted, one line" do
      node = MishkaPageHeader.page_header(%{title: "A", subtitle: "B"})
      sub = Enum.find(find_all(node, :text), &(&1.props[:text] == "B"))

      assert sub.props.text_size == :sm
      assert sub.props.text_color == :muted
      assert sub.props.max_lines == 1
    end

    test "max_font_scale: :none lifts the cap" do
      node = MishkaPageHeader.page_header(%{title: "A", max_font_scale: :none})
      title = Enum.find(find_all(node, :text), &(&1.props[:text] == "A"))

      refute Map.has_key?(title.props, :max_font_scale)
    end

    test "every value is overridable" do
      node =
        MishkaPageHeader.page_header(%{
          title: "A",
          title_size: 24,
          subtitle: "B",
          subtitle_color: :primary,
          gap: 8
        })

      title = Enum.find(find_all(node, :text), &(&1.props[:text] == "A"))
      sub = Enum.find(find_all(node, :text), &(&1.props[:text] == "B"))

      assert title.props.text_size == 24
      assert sub.props.text_color == :primary
      assert Enum.any?(find_all(node, :spacer), &(&1.props[:size] == 8))
    end
  end
end
