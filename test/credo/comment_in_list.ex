# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

defmodule MishkaChelekom.Credo.CommentInList do
  @moduledoc """
  A comment inside a list or a map becomes a line of the `@moduledoc` or the `@doc` of what holds it. Only a line that
  goes away soon may have one, `# TODO: <what to do>`.
  """

  use Credo.Check,
    base_priority: :high,
    category: :readability,
    explanations: [check: @moduledoc]

  alias Credo.{Code, IssueMeta}

  @kept ["# TODO:", "# credo:"]

  @impl true
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)

    {ast, comments} =
      source_file
      |> SourceFile.source()
      |> Elixir.Code.string_to_quoted_with_comments!(
        literal_encoder: &{:ok, {:__block__, &2, [&1]}},
        token_metadata: true
      )

    ranges = Code.prewalk(ast, &ranges/2, [])

    for %{line: line, text: text} <- comments,
        not String.starts_with?(text, @kept),
        Enum.any?(ranges, &(line in &1)) do
      format_issue(issue_meta,
        message: "Say this in the @doc or @moduledoc, not in a comment inside a list or a map.",
        trigger: text,
        line_no: line
      )
    end
  end

  defp ranges({:__block__, meta, [list]} = ast, ranges) when is_list(list),
    do: {ast, range(meta) ++ ranges}

  defp ranges({:%{}, meta, _pairs} = ast, ranges), do: {ast, range(meta) ++ ranges}
  defp ranges(ast, ranges), do: {ast, ranges}

  defp range(meta) do
    case meta[:closing] do
      nil -> []
      closing -> [meta[:line]..closing[:line]//1]
    end
  end
end
