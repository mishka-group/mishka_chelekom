defmodule MishkaMob.Components.MishkaSectionLabelTest do
  # async: false — Mob.ScreenCase starts the globally-named `Mob.State`.
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.MishkaSectionLabel

  describe "structure" do
    test "is a row: the rule, the label, a flexing spacer and the trailing slot" do
      node =
        MishkaSectionLabel.section_label(%{
          label: "Recently watched",
          dash_color: :primary,
          trailing: "See all"
        })

      assert node.type == :column
      [row] = node.children
      assert row.type == :row

      assert text(row) =~ "Recently watched"
      assert text(row) =~ "See all"
      assert Enum.any?(row.children, &(&1.type == :spacer and &1.props[:weight] == 1.0))
    end

    test "the rule is 13x2 by default, with the colour it was given" do
      node = MishkaSectionLabel.section_label(%{label: "A", dash_color: :primary})
      [row] = node.children
      dash = Enum.find(row.children, &(&1.type == :box))

      assert dash.props.width == 13
      assert dash.props.height == 2
      assert dash.props.background == :primary
    end

    test "dash: false removes the rule and its gap" do
      node = MishkaSectionLabel.section_label(%{label: "No rule", dash: false})
      [row] = node.children

      refute Enum.any?(row.children, &(&1.type == :box))
      assert hd(row.children).type == :text
    end

    test "a symbol-free label still draws its rule" do
      node = MishkaSectionLabel.section_label(%{label: "Coming up"})
      [row] = node.children

      assert Enum.any?(row.children, &(&1.type == :box))
    end
  end

  describe "case is the caller's question" do
    test "uppercase: true upcases a Latin label" do
      node = MishkaSectionLabel.section_label(%{label: "Watching", uppercase: true})
      assert text(node) =~ "WATCHING"
    end

    test "the default leaves the label as written" do
      node = MishkaSectionLabel.section_label(%{label: "Watching"})
      drawn = text(node)

      assert drawn =~ "Watching"
      refute drawn =~ "WATCHING"
    end

    test "an Arabic label is drawn as written — upcasing is a no-op there" do
      node = MishkaSectionLabel.section_label(%{label: "الأقسام", uppercase: true})
      assert text(node) =~ "الأقسام"
    end
  end

  describe "fonts" do
    test "the label's face reaches the node as Mob's `font`, never `font_family`" do
      node = MishkaSectionLabel.section_label(%{label: "A", font_family: "mono"})
      label = Enum.find(find_all(node, :text), &(&1.props[:text] == "A"))

      assert label.props.font == "mono"
      refute Map.has_key?(label.props, :font_family)
    end
  end

  describe "trailing and tail" do
    test "a string trailing takes its own tap and size" do
      node =
        MishkaSectionLabel.section_label(%{
          label: "A",
          trailing: "See all",
          trailing_tap: :see_all,
          trailing_size: 12
        })

      trailing = Enum.find(find_all(node, :text), &(&1.props[:text] == "See all"))

      assert trailing.props.on_tap == {self(), :see_all}
      assert trailing.props.text_size == 12
    end

    test "tail draws the space under the row, and none by default" do
      plain = MishkaSectionLabel.section_label(%{label: "A"})
      [row] = plain.children
      assert length(plain.children) == 1

      tailed = MishkaSectionLabel.section_label(%{label: "A", tail: 12})
      assert length(tailed.children) == 2
      assert Enum.any?(find_all(tailed, :spacer), &(&1.props[:size] == 12))
      assert row.type == :row
    end
  end

  describe "a bare call already looks like a section label" do
    test "the label is small, semibold, tracked and muted, and the rule is primary" do
      node = MishkaSectionLabel.section_label(%{label: "Plain"})
      label = Enum.find(find_all(node, :text), &(&1.props[:text] == "Plain"))

      assert label.props.text_size == :xs
      assert label.props.font_weight == :semibold
      assert label.props.letter_spacing == 0.16
      assert label.props.text_color == :muted

      [row] = node.children
      dash = Enum.find(row.children, &(&1.type == :box))
      assert dash.props.background == :primary
    end

    test "a set size and colour replace the defaults" do
      node =
        MishkaSectionLabel.section_label(%{label: "Big", text_size: 13, color: :on_surface})

      label = Enum.find(find_all(node, :text), &(&1.props[:text] == "Big"))
      assert label.props.text_size == 13
      assert label.props.text_color == :on_surface
    end
  end
end
