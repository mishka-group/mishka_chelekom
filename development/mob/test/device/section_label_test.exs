defmodule MishkaMob.Device.SectionLabelTest do
  @moduledoc """
  Device tests for the Section Label page: the rule, the label in its two
  cases, the trailing control and the Persian line.
  """
  use MishkaMob.DeviceCase, page: :section_label

  test "a section label draws its label, rule and trailing" do
    assert_text("RECENTLY WATCHED")
    assert_text("See all")
    assert_text("Coming up")
  end

  test "the no-caps example draws a Persian label and an English one" do
    assert_text("بخش‌ها")
    assert_text("sections")
  end

  test "the page renders the props table" do
    for heading <- ["A section label", "With a trailing control and a tail", "Props"] do
      assert_text(heading)
    end
  end
end
