defmodule MishkaMob.Components.MishkaListRowTest do
  # async: false — Mob.ScreenCase starts the globally-named `Mob.State`.
  use Mob.ScreenCase, async: false

  import Mob.Sigil

  alias MishkaMob.Components.MishkaListRow

  describe "structure" do
    test "is a row whose text column takes the space between the slots" do
      node =
        MishkaListRow.list_row(%{
          icon: "settings",
          title: "Settings",
          sub: "Account, appearance",
          trailing: "›"
        })

      assert node.type == :row
      assert text(node) =~ "Settings"
      assert text(node) =~ "Account, appearance"
      assert text(node) =~ "›"

      column = Enum.find(node.children, &(&1.type == :column))
      assert column.props.weight == 1.0
    end

    test "a row with no leading slot starts with the text" do
      node = MishkaListRow.list_row(%{title: "Only a title"})

      assert text(node) == "Only a title"
      refute Enum.any?(node.children, &(&1.type == :text and &1.props[:text] == ""))
    end

    test "the leading node wins over the icon string" do
      avatar = ~MOB(<Box width={30} height={30} />)

      node =
        MishkaListRow.list_row(%{leading: avatar, icon: "settings", title: "Ada"})

      drawn = text(node)
      refute drawn =~ "settings"
      assert drawn =~ "Ada"
    end

    # `<Spacer size={0} />` is not inert: `mobChildWeight` gives a sizeless
    # spacer `weight: 1`, so a zero gap beside the weighted body took half the
    # row. Found on a phone in Kati's book-detail Follow row.
    test "a zero trailing gap leaves no weighted spacer in the row" do
      node =
        MishkaListRow.list_row(%{
          leading: %{type: :box, props: %{width: 30, height: 30}, children: []},
          title: "Follow John Siddique",
          trailing: %{type: :box, props: %{width: 46, height: 28}, children: []},
          trailing_gap: 0
        })

      assert Enum.all?(find_all(node, :spacer), &(&1.props[:size] != 0))

      weighted = Enum.filter(node.children, &(Map.get(&1.props, :weight) == 1.0))
      assert length(weighted) == 1, "only the text column may hold the free space"
    end

    test "children replace the title and the sub" do
      node =
        MishkaListRow.list_row(%{title: "ignored", sub: "ignored too"}, [
          ~MOB(<Text text="Custom body" />)
        ])

      drawn = text(node)
      assert drawn =~ "Custom body"
      refute drawn =~ "ignored"
    end
  end

  describe "a bare call already looks like a row" do
    test "the title takes the theme's base size, semibold, on the surface" do
      node = MishkaListRow.list_row(%{title: "Plain"})
      title = Enum.find(find_all(node, :text), &(&1.props[:text] == "Plain"))

      assert title.props.text_size == :base
      assert title.props.font_weight == :semibold
      assert title.props.text_color == :on_surface

      # The face is the app's, never the component's.
      refute Map.has_key?(title.props, :font_family)
    end

    test "a sub line is small and muted" do
      node = MishkaListRow.list_row(%{title: "A", sub: "B"})
      sub = Enum.find(find_all(node, :text), &(&1.props[:text] == "B"))

      assert sub.props.text_size == :sm
      assert sub.props.text_color == :muted
    end

    test "a set size replaces the default" do
      node = MishkaListRow.list_row(%{title: "Sized", title_size: 14})
      title = Enum.find(find_all(node, :text), &(&1.props[:text] == "Sized"))

      assert title.props.text_size == 14
    end

    test "a sub leaves a default gap of 3 and takes its own when given" do
      spaced = MishkaListRow.list_row(%{title: "A", sub: "B"})
      assert Enum.any?(find_all(spaced, :spacer), &(&1.props[:size] == 3))

      given = MishkaListRow.list_row(%{title: "A", sub: "B", text_gap: 6})
      assert Enum.any?(find_all(given, :spacer), &(&1.props[:size] == 6))
    end
  end

  describe "fonts" do
    test "the glyph's face reaches the node as Mob's `font`" do
      node = MishkaListRow.list_row(%{title: "A", icon: "settings", icon_font: "symbols"})
      glyph = Enum.find(find_all(node, :text), &(&1.props[:text] == "settings"))

      assert glyph.props.font == "symbols"
      refute Map.has_key?(glyph.props, :font_family)
    end
  end

  describe "events" do
    test "a bare tag becomes the {pid, tag} pair the renderer registers" do
      node = MishkaListRow.list_row(%{title: "Tap me", on_tap: :open_settings})

      assert node.props.on_tap == {self(), :open_settings}
    end

    test "a disabled row carries no handler" do
      node =
        MishkaListRow.list_row(%{
          title: "Off",
          disabled: true,
          on_tap: :never,
          on_long_press: :never
        })

      refute Map.has_key?(node.props, :on_tap)
      refute Map.has_key?(node.props, :on_long_press)
    end
  end
end
