defmodule MishkaMob.Components.MishkaBarChartTest do
  # async: false — Mob.ScreenCase starts the globally-named `Mob.State`.
  use Mob.ScreenCase, async: false

  alias MishkaMob.Components.MishkaBarChart

  doctest MishkaMob.Components.MishkaBarChart

  @red 0xFFB3564E
  @blue 0xFF5B7CA8
  @black 0xFF1A1917
  @bands [@red, @blue, @black]

  defp band_colors(node) do
    for %{type: :box, props: %{background: color}} <- Mob.ScreenCase.flatten(node),
        color in @bands,
        do: color
  end

  defp texts(node), do: Enum.filter(Mob.ScreenCase.flatten(node), &(&1.type == :text))

  describe "bands" do
    test "a column stacks them from the baseline, so the first colour is at the bottom" do
      chart =
        MishkaBarChart.bar_chart(
          rows: [%{label: "A", value: 10, colors: @bands}],
          orientation: :vertical
        )

      # A Column lays out top-down: the last child is the one on the baseline.
      assert band_colors(chart) == Enum.reverse(@bands)
    end

    test "a horizontal bar runs them from its start" do
      chart = MishkaBarChart.bar_chart(rows: [%{label: "A", value: 10, colors: @bands}])

      assert band_colors(chart) == @bands
    end

    test "a band with no share is left out instead of becoming a zero weight" do
      for orientation <- [:horizontal, :vertical] do
        chart =
          MishkaBarChart.bar_chart(
            rows: [%{label: "A", value: 10, segments: [{0, @red}, {-1, @black}, {1, @blue}]}],
            orientation: orientation
          )

        flat = Mob.ScreenCase.flatten(chart)

        assert band_colors(chart) == [@blue], "#{orientation} kept a share-less band"

        refute Enum.any?(flat, &(is_number(&1.props[:weight]) and &1.props[:weight] <= 0)),
               "#{orientation} sent a non-positive weight"
      end
    end

    test "a column's bands add up to exactly its filled height" do
      # Three equal bands of 10 points: rounding each on its own gives 3 + 3 + 3.
      chart =
        MishkaBarChart.bar_chart(
          rows: [%{label: "A", value: 10, colors: @bands}],
          orientation: :vertical,
          height: 10
        )

      heights =
        for %{type: :box, props: %{background: c, height: h}} <- Mob.ScreenCase.flatten(chart),
            c in @bands,
            do: h

      assert Enum.sum(heights) == 10
    end

    test "a row with no usable band keeps its flat fill in both orientations" do
      green = 0xFF16A34A

      for orientation <- [:horizontal, :vertical] do
        chart =
          MishkaBarChart.bar_chart(
            rows: [%{label: "A", value: 10, color: green, segments: [{0, @red}]}],
            orientation: orientation
          )

        assert Enum.any?(Mob.ScreenCase.flatten(chart), &(&1.props[:background] == green)),
               "#{orientation} dropped the fill"
      end
    end
  end

  describe "fonts" do
    test "a set face reaches every Text as `font`, the key mob reads" do
      for orientation <- [:horizontal, :vertical] do
        chart =
          MishkaBarChart.bar_chart(
            rows: [%{label: "Action", value: 6}],
            show_values: true,
            label_font: "serif",
            value_font: "mono",
            orientation: orientation
          )

        texts = texts(chart)
        assert Enum.map(texts, & &1.props[:font]) |> Enum.sort() == ["mono", "serif"]
        refute Enum.any?(texts, &Map.has_key?(&1.props, :font_family))
      end
    end

    test "an unset face leaves no font key, so the theme's font applies" do
      for orientation <- [:horizontal, :vertical] do
        chart =
          MishkaBarChart.bar_chart(
            rows: [%{label: "Action", value: 6}],
            show_values: true,
            orientation: orientation
          )

        texts = texts(chart)
        assert [_, _] = texts
        refute Enum.any?(texts, &Map.has_key?(&1.props, :font)), "#{orientation} left a font key"
      end
    end
  end

  test "renders empty" do
    assert_renderable(MishkaBarChart.bar_chart())
  end
end
