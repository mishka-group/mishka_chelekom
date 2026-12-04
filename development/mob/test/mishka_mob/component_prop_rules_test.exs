defmodule MishkaMob.ComponentPropRulesTest do
  # The rules PR #564 had to fix one component at a time, enforced over the
  # source so the next component cannot bring them back. Each one renders
  # successfully and is silently wrong, which is the expensive kind.
  use ExUnit.Case, async: true

  @components Path.expand("../../lib/mishka_mob/components/*.ex", __DIR__)

  defp sources do
    for path <- Path.wildcard(@components), into: %{} do
      # Line comments talk about these tags; only the markup is scanned.
      text =
        path
        |> File.read!()
        |> String.split("\n")
        |> Enum.reject(&String.starts_with?(String.trim_leading(&1), "#"))
        |> Enum.join("\n")

      {Path.basename(path), text}
    end
  end

  test "no Text is given font_family — the bridges read `font`" do
    offenders =
      for {file, text} <- sources(),
          [tag] <- Regex.scan(~r/<Text\b[^>]*>/s, text),
          String.contains?(tag, "font_family="),
          do: {file, tag}

    assert offenders == [],
           "Text reads `font`; these carry a dead `font_family`: " <> inspect(offenders)
  end

  test "no Text is given a bare weight — that is a layout weight, not type" do
    offenders =
      for {file, text} <- sources(),
          [tag] <- Regex.scan(~r/<Text\b[^>]*>/s, text),
          String.match?(tag, ~r/\bweight=/),
          do: {file, tag}

    assert offenders == [],
           "a Text styles with `font_weight`; these carry a dead `weight`: " <> inspect(offenders)
  end

  test "no Spacer is given a zero size — a sizeless spacer takes the free axis" do
    offenders =
      for {file, text} <- sources(),
          [tag] <- Regex.scan(~r/<Spacer\b[^>]*>/s, text),
          String.match?(tag, ~r/size=\{\s*0\s*\}/),
          do: {file, tag}

    assert offenders == [],
           "a zero-size Spacer gets weight 1; draw an empty Box or nothing: " <>
             inspect(offenders)
  end
end
