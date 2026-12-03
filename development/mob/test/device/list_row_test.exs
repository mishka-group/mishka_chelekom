defmodule MishkaMob.Device.ListRowTest do
  @moduledoc """
  Device tests for the List Row page: the row draws its slots, the glyph and
  the string trailing reach the native layer, and a tap on the row reaches the
  page's handler — the half a node-tree assertion cannot see.
  """
  use MishkaMob.DeviceCase, page: :list_row

  test "a settings row draws its icon, title, sub and trailing" do
    assert_text("Settings")
    assert_text("Account, appearance, data")
    assert_text("›")
  end

  test "a node leading slot and a node trailing slot both draw" do
    assert_text("Ada Lovelace")
    assert_text("Mathematician")
    assert_shown("lr-switch")
  end

  test "tapping the row reaches the page" do
    assert_text("Tapped: none")

    tap("lr-row")

    assert_text("Tapped: Settings")
  end

  test "the page renders every example and the props table" do
    for heading <- ["A settings row", "A row with a node for its leading slot", "Props"] do
      assert_text(heading)
    end
  end
end
