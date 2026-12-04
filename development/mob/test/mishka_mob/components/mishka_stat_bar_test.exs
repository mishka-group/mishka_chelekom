defmodule MishkaMob.Components.MishkaStatBarTest do
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.{MishkaNotificationPreview, MishkaStatBar}

  doctest MishkaMob.Components.MishkaStatBar
  doctest MishkaMob.Components.MishkaNotificationPreview

  describe "the fraction" do
    test "clamps both ends and reads a missing value as empty" do
      assert MishkaStatBar.fraction(0.4) == 0.4
      assert MishkaStatBar.fraction(1.4) == 1.0
      assert MishkaStatBar.fraction(-2) == 0.0
      assert MishkaStatBar.fraction(nil) == 0.0
    end
  end

  describe "the row" do
    test "is a text row over a drawn bar, with the bar tagged" do
      node = MishkaStatBar.stat_bar(label: "Action", value: 0.6, value_text: "6h", id: "hours")

      assert node.type == :column
      assert node.props.id == "hours"

      bar =
        Enum.find(
          Mob.ScreenCase.flatten(node),
          &(&1.type == :box and &1.props[:id] == "hours-bar")
        )

      assert bar, "the bar did not take the id"
      assert bar.props.height == 6
    end

    test "both texts are optional" do
      texts =
        MishkaStatBar.stat_bar(value: 0.2)
        |> Mob.ScreenCase.flatten()
        |> Enum.filter(&(&1.type == :text))

      assert texts == []
    end

    test "colours, sizes, family and weight are passed through" do
      node =
        MishkaStatBar.stat_bar(
          label: "Storage",
          value_text: "90%",
          label_size: 15,
          label_color: 0xFF112233,
          value_color: 0xFF445566,
          value_weight: "semibold",
          font_family: "mono",
          height: 10,
          corner_radius: 5,
          color: 0xFF16A34A,
          track_color: 0xFFEEEEEE
        )

      flat = Mob.ScreenCase.flatten(node)
      label = Enum.find(flat, &(&1.type == :text and &1.props.text == "Storage"))
      value = Enum.find(flat, &(&1.type == :text and &1.props.text == "90%"))
      bar = Enum.find(flat, &(&1.type == :box and &1.props.height == 10))

      assert label.props.text_size == 15
      assert label.props.text_color == 0xFF112233
      assert value.props.font_weight == "semibold"
      assert label.props.font == "mono"
      refute Map.has_key?(label.props, :font_family)
      assert bar, "the bar's height did not reach it"
    end

    test "font_family reaches every Text, leading glyph included, as `font`" do
      texts =
        MishkaStatBar.stat_bar(
          leading: "●",
          label: "Storage",
          value_text: "90%",
          font_family: "mono"
        )
        |> Mob.ScreenCase.flatten()
        |> Enum.filter(&(&1.type == :text))

      assert [_, _, _] = texts
      assert Enum.all?(texts, &(&1.props[:font] == "mono"))
      refute Enum.any?(texts, &Map.has_key?(&1.props, :font_family))
    end

    test "with no font_family no Text carries a font key, so the theme's font applies" do
      texts =
        MishkaStatBar.stat_bar(leading: "●", label: "Storage", value_text: "90%")
        |> Mob.ScreenCase.flatten()
        |> Enum.filter(&(&1.type == :text))

      assert [_, _, _] = texts

      refute Enum.any?(
               texts,
               &(Map.has_key?(&1.props, :font) or Map.has_key?(&1.props, :font_family))
             )
    end

    test "a zero or negative gap leaves no flexible Spacer behind" do
      for gap <- [0, 0.0, -4] do
        spacers =
          MishkaStatBar.stat_bar(
            leading: "●",
            leading_gap: gap,
            label: "Storage",
            label_flex: 1.0,
            label_gap: gap,
            value_text: "90%",
            value: 1.0,
            gap: gap
          )
          |> Mob.ScreenCase.flatten()
          |> Enum.filter(&(&1.type == :spacer))

        # A Spacer with neither a positive size nor a weight is flexible on iOS.
        assert Enum.all?(spacers, fn %{props: props} ->
                 Map.has_key?(props, :weight) or (is_number(props[:size]) and props[:size] > 0)
               end),
               "gap #{inspect(gap)} sent a flexible Spacer"
      end
    end
  end

  describe "the notification preview" do
    test "joins the app and the clock, and takes all four strings" do
      node =
        MishkaNotificationPreview.notification(
          app: "KATI",
          time: "19:15",
          title: "Dinner",
          body: "Prep the miso.",
          icon: "●",
          id: "preview"
        )

      texts = for %{type: :text, props: %{text: text}} <- Mob.ScreenCase.flatten(node), do: text

      assert "KATI · 19:15" in texts
      assert "Dinner" in texts
      assert "Prep the miso." in texts
      assert node.props.id == "preview"
    end

    test "a missing half of the line does not leave a dangling middot" do
      assert MishkaNotificationPreview.app_line("KATI", nil) == "KATI"
      assert MishkaNotificationPreview.app_line(nil, "08:00") == "08:00"
      assert MishkaNotificationPreview.app_line(nil, nil) == nil
    end

    test "a node icon is used as given" do
      icon = %{type: :box, props: %{width: 20, height: 20}, children: []}
      node = MishkaNotificationPreview.notification(title: "x", icon: icon)

      assert Enum.any?(Mob.ScreenCase.flatten(node), &(&1 == icon))
    end

    test "a missing icon or app line leaves no flexible Spacer and no icon gap" do
      for layout <- [:inline, :stacked] do
        flat =
          MishkaNotificationPreview.notification(title: "Dinner", layout: layout, icon_gap: 17)
          |> Mob.ScreenCase.flatten()

        spacers = Enum.filter(flat, &(&1.type == :spacer))

        # A Spacer with no positive size is flexible on iOS and eats the row.
        assert Enum.all?(spacers, &(is_number(&1.props[:size]) and &1.props[:size] > 0)),
               "#{layout} left a flexible Spacer"

        refute Enum.any?(spacers, &(&1.props[:size] == 17)), "#{layout} kept the icon gap"
      end

      flat =
        MishkaNotificationPreview.notification(title: "Dinner", icon: "●", icon_gap: 17)
        |> Mob.ScreenCase.flatten()

      assert Enum.any?(flat, &(&1.type == :spacer and &1.props[:size] == 17))
    end

    test "a zero gap is no Spacer at all, in either layout" do
      for layout <- [:inline, :stacked] do
        flat =
          MishkaNotificationPreview.notification(
            app: "KATI",
            title: "Dinner",
            body: "Prep the miso.",
            icon: "●",
            layout: layout,
            icon_gap: 0,
            line_gap: 0,
            body_gap: 0
          )
          |> Mob.ScreenCase.flatten()

        refute Enum.any?(flat, &(&1.type == :spacer)), "#{layout} sent a zero-size Spacer"
      end
    end

    test "app font, tracking and body line height reach their Text" do
      flat =
        MishkaNotificationPreview.notification(
          app: "KATI",
          app_font: "mono",
          app_letter_spacing: 1.2,
          body: "Prep the miso.",
          body_line_height: 1.4
        )
        |> Mob.ScreenCase.flatten()

      line = Enum.find(flat, &(&1.type == :text and &1.props.text == "KATI"))
      body = Enum.find(flat, &(&1.type == :text and &1.props.text == "Prep the miso."))

      assert line.props.font == "mono"
      assert line.props.letter_spacing == 1.2
      refute Map.has_key?(line.props, :font_family)
      assert body.props.line_height == 1.4
    end

    test "unset font, tracking, weight and line height leave no keys behind" do
      flat =
        MishkaNotificationPreview.notification(
          app: "KATI",
          title: "Dinner",
          body: "Prep the miso."
        )
        |> Mob.ScreenCase.flatten()

      line = Enum.find(flat, &(&1.type == :text and &1.props.text == "KATI"))
      title = Enum.find(flat, &(&1.type == :text and &1.props.text == "Dinner"))
      body = Enum.find(flat, &(&1.type == :text and &1.props.text == "Prep the miso."))

      refute Map.has_key?(line.props, :font)
      refute Map.has_key?(line.props, :font_family)
      refute Map.has_key?(line.props, :letter_spacing)
      refute Map.has_key?(title.props, :font_weight)
      refute Map.has_key?(body.props, :font_weight)
      refute Map.has_key?(body.props, :line_height)
    end
  end

  test "both render empty" do
    assert_renderable(MishkaStatBar.stat_bar())
    assert_renderable(MishkaNotificationPreview.notification())
  end
end
