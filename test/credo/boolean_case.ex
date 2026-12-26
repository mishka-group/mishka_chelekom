# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

defmodule MishkaChelekom.Credo.BooleanCase do
  @moduledoc """
  A `case` on `true` and `false` is an `if`, or better two function heads:

      if allowed?(actor, site_id), do: written(site_id, actor), else: {:error, sentence()}

  At the end of a pipe a `case` may stay, since an `if` would break the pipe.
  """

  use Credo.Check,
    base_priority: :high,
    category: :refactor,
    explanations: [check: @moduledoc]

  alias Credo.{Code, IssueMeta}

  @impl true
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)

    source_file
    |> Code.prewalk(&found/2, [])
    |> Enum.map(fn line ->
      format_issue(issue_meta,
        message: "Write this case on true and false as an if or as two function heads.",
        trigger: "case",
        line_no: line
      )
    end)
  end

  defp found({:case, meta, [_asked, [do: clauses]]} = ast, lines) when is_list(clauses) do
    if clauses |> Enum.map(&head/1) |> Enum.sort() |> boolean?(),
      do: {ast, [meta[:line] | lines]},
      else: {ast, lines}
  end

  defp found(ast, lines), do: {ast, lines}

  defp head({:->, _meta, [[answer], _body]}) when is_boolean(answer), do: answer
  defp head({:->, _meta, [[{name, _name_meta, nil}], _body]}) when is_atom(name), do: :other
  defp head(_clause), do: :none

  defp boolean?(heads), do: heads in [[false, true], [:other, true], [false, :other]]
end
