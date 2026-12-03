defmodule MishkaMob.Device.RatingTest do
  use MishkaMob.DeviceCase, page: :rating

  test "the rating rows draw their glyphs" do
    assert_text("★")
    assert_text("☆")
  end

  test "a tap on a cell's half sets a value" do
    assert_text("Picked: 0.0")

    tap("rating-pick")

    assert_eventually(fn ->
      texts = texts()
      Enum.any?(texts, &(&1 =~ "Picked:" and &1 != "Picked: 0.0"))
    end)
  end

  test "the page renders every example and the props table" do
    for heading <- ["Whole stars", "Halves", "A star you can press twice", "Props"] do
      assert_text(heading)
    end
  end
end
