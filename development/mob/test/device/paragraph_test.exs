defmodule MishkaMob.Device.ParagraphTest do
  use MishkaMob.DeviceCase, page: :paragraph

  test "the paragraphs draw" do
    assert_text("Kati counts meals from a plan.")
    assert_text("Only you see it")
  end

  test "the page renders its examples and the props table" do
    for heading <- ["A body paragraph", "Muted, capped, with looser leading", "Props"] do
      assert_text(heading)
    end
  end
end
