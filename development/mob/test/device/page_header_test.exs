defmodule MishkaMob.Device.PageHeaderTest do
  @moduledoc """
  Device tests for the Page Header page: both lines draw, the trailing control
  draws, and the props table is reachable.
  """
  use MishkaMob.DeviceCase, page: :page_header

  test "a page title draws its two lines" do
    assert_text("Health")
    assert_text("TODAY")
    assert_text("Settings")
    assert_text("YOUR KATI")
  end

  test "the overridden example draws its own values" do
    assert_text("Recently watched")
    assert_text("7 FILMS · 12 EPISODES")
  end

  test "the page renders every example and the props table" do
    for heading <- ["A page title", "With a trailing control", "Every value is a prop", "Props"] do
      assert_text(heading)
    end
  end
end
