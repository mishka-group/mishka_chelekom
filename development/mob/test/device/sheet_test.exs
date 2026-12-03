defmodule MishkaMob.Device.SheetTest do
  use MishkaMob.DeviceCase, page: :sheet

  test "the sheet draws its title and its body" do
    assert_text("New goal")
    assert_text("A goal says what to count and by when.")
  end

  test "a long sheet keeps its commit reachable after scrolling" do
    assert_text("A long sheet")

    %{max_offset: {_x, max_y}} = Mob.Test.scroll_info(device!(), "page")
    assert max_y > 0
  end
end
