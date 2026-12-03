defmodule MishkaMob.Device.IconTest do
  use MishkaMob.DeviceCase, page: :icon

  test "the icons draw" do
    assert_text("🔍")
    assert_text("⚙️")
    assert_text("⭐")
    assert_text("✕")
  end

  test "the page renders its examples and props table" do
    for heading <- ["An icon", "A glyph that is the control", "Props"] do
      assert_text(heading)
    end
  end
end
