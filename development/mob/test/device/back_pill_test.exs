defmodule MishkaMob.Device.BackPillTest do
  use MishkaMob.DeviceCase, page: :back_pill

  test "both pills draw their labels" do
    assert_text("Health")
    assert_text("Library")
  end

  test "the page renders its examples and props table" do
    for heading <- ["A back pill", "Measured by props", "Props"] do
      assert_text(heading)
    end
  end
end
