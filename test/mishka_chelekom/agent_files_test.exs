# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

defmodule MishkaChelekom.AgentFilesTest do
  use ExUnit.Case, async: true

  @moduledoc """
  Holds the files for agents against the repo: what is written is reachable and points at something. A page that goes
  stale fails here, by its name.
  """

  @index "docs/INDEX.md"
  @adrs "docs/adr/README.md"
  @template "docs/adr/adr-template.md"
  # The usage rules name files of the project that uses us, not of this repo.
  @not_ours ~r"^(docs/handoffs|\.claude|usage-rules)/|^usage-rules\.md|^CHANGELOG|^FRICTION"
  @roots ~w(docs/ usage-rules/ .claude/ lib/ test/ config/ priv/)

  # The hard rules every Mishka repo shares, in their order. Those of the CMS's extensions alone
  # are not here. A rule taken out, renamed or renumbered fails here: it is changed here only when
  # the owner changes it.
  @rules [
    "Think before coding",
    "Simplicity first",
    "Reuse before you write, mishka_cms_core first",
    "Ash for everything",
    "Plugin-based everywhere",
    "mishka_gervaz for every table and every form, no exception",
    "Performance and safety first",
    "Local-only stays local",
    "Newest versions",
    "Private stays private",
    "No secrets",
    "Generate with Igniter, never by hand or with plain mix",
    "guarded_struct for every shape, in its advanced form",
    "Read the newest docs first",
    "Spark DSLs are kept current before every commit.",
    "Every macro is a Spark DSL, an Ash extension when it can be",
    "Apache-2.0 and REUSE",
    "Every word a person reads goes through gettext, the CMS's way",
    "The code style is the `mishka-code-design` skill, always",
    "Telemetry wherever it helps, the mishka_installer way",
    "The Ash ecosystem first, checked deeply in the newest docs",
    "Ash's newest features are re-checked at every Ash bump",
    "Read the library's source before writing a helper for it",
    "One copy of each helper, in the closest folder of its callers"
  ]

  # Sentences a rule has lost before.
  @sentences [
    "if 200 lines could be 50, rewrite. Never cut validation, security or error handling to get there."
  ]

  test "every page is reachable, every agent is led to AGENTS.md, and it holds every hard rule" do
    led = ~w(CLAUDE.md GEMINI.md .cursorrules .github/copilot-instructions.md)

    assert files(["docs/**"]) -- reached([@index], []) == []
    assert Enum.reject(led, &(File.read!(&1) =~ "AGENTS.md")) == []

    text = File.read!("AGENTS.md")
    words = String.replace(text, ~r/\s+/, " ")

    [_before, rules] = String.split(text, "\n## Hard rules\n")

    held =
      for [_all, number, name] <- Regex.scan(~r/^(\d+)\. \*\*(.+?)\*\*/ms, rules),
          do: {String.to_integer(number), String.replace(name, ~r/\s+/, " ")}

    assert Enum.take(held, length(@rules)) ==
             Enum.with_index(@rules, fn name, at -> {at + 1, name} end)

    assert Enum.reject(@sentences, &String.contains?(words, &1)) == []

    for heading <- ["The loop", "Testing", "Commits and the end of a task", "Task end"] do
      assert {heading, text =~ "\n## #{heading}\n"} == {heading, true}
    end
  end

  test "AGENTS.md and the pages of principles stay short enough to be read, and each page says when it is opened" do
    pages = Path.wildcard("docs/principles/*.md") -- ["docs/principles/README.md"]

    assert words("AGENTS.md") <= 2_600
    assert Enum.reject(pages, &(words(&1) <= 600)) == []
    assert Enum.map(pages, &Path.basename/1) -- links("docs/principles/README.md") == []
    assert File.read!("AGENTS.md") =~ "docs/principles/README.md"
  end

  test "each decision has a number of its own and is in the list" do
    adrs = Enum.map(adr_files(), &Path.basename/1)

    assert twice(Enum.map(adrs, &String.slice(&1, 0, 4))) == []
    assert adrs -- links(@adrs) == []
  end

  test "each decision has every heading of the template, filled" do
    wanted = shape(File.read!(@template))

    for file <- adr_files() do
      text = File.read!(file)

      assert {file, wanted -- shape(text)} == {file, []}
      refute {file, without_code(text) =~ ~r/<[^>\n]*>|…/u} == {file, true}
      assert {file, empty_sections(text)} == {file, []}
    end
  end

  test "a link or a path in the files for agents points at something" do
    pages =
      files([
        "*.md",
        "docs/**/*.md",
        "usage-rules/*.md",
        ".claude/skills/{mishka-*,verify}/**/*.md"
      ])

    assert for(page <- pages, link <- links(page), not there?(page, link), do: {page, link}) == []

    assert for(
             page <- pages,
             not (page =~ @not_ours),
             path <- paths(File.read!(page)),
             not (path =~ ~r"^priv/(repo|resource_snapshots)"),
             not File.exists?(path),
             do: {page, path}
           ) == []
  end

  test "the usage rules ship with the package" do
    assert ["usage-rules.md", "usage-rules"] -- Mix.Project.config()[:package][:files] == []
  end

  defp adr_files, do: Path.wildcard("docs/adr/[0-9]*.md")

  # The headings and the header lines an ADR is made of.
  defp shape(text) do
    for [line] <- Regex.scan(~r/^(?:## .+|- (?:Status|Date|Decision makers|Links):)/m, text),
        do: line
  end

  defp empty_sections(text) do
    for section <- text |> String.split(~r/^## /m) |> tl(),
        [name, body] = String.split(section, "\n", parts: 2),
        String.trim(body) == "",
        do: name
  end

  defp files(patterns) do
    patterns
    |> Enum.flat_map(&Path.wildcard(&1, match_dot: true))
    |> Enum.uniq()
    |> Enum.filter(&File.regular?/1)
  end

  defp reached([], seen), do: seen

  defp reached([page | rest], seen) do
    if page in seen, do: reached(rest, seen), else: reached(next(page) ++ rest, [page | seen])
  end

  defp next(page) do
    case Path.extname(page) do
      ".md" -> page |> links() |> Enum.map(&resolve(page, &1)) |> Enum.filter(&File.regular?/1)
      _another -> []
    end
  end

  defp links(page) do
    for [_all, link] <- Regex.scan(~r/\]\(([^)\s]+)\)/, without_code_blocks(File.read!(page))),
        not (link =~ ~r"^(https?:|mailto:|#)"),
        do: link |> String.split("#") |> hd()
  end

  defp without_code_blocks(text), do: String.replace(text, ~r/^ *```.*?^ *```/ms, "")

  defp without_code(text),
    do: text |> without_code_blocks() |> String.replace(~r/`[^`\n]*`/, "")

  defp resolve(page, link),
    do: page |> Path.dirname() |> Path.join(link) |> Path.expand() |> Path.relative_to_cwd()

  # The rules of a package that is a checkout beside this one are not in `deps/`.
  defp there?(page, link) do
    path = resolve(page, link)

    case Path.split(path) do
      ["deps", package | _rest] -> File.exists?(path) or not File.dir?(Path.join("deps", package))
      _ours -> File.exists?(path)
    end
  end

  defp paths(text) do
    for [_all, path] <- Regex.scan(~r/`([^`\s<>*{}…]+)`/u, without_code_blocks(text)),
        String.starts_with?(path, @roots),
        do: String.replace(path, ~r/:\d.*$/, "")
  end

  defp words(page), do: page |> File.read!() |> String.split() |> length()

  defp twice(list), do: Enum.uniq(list -- Enum.uniq(list))
end
