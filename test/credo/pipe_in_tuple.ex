# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

defmodule MishkaChelekom.Credo.PipeInTuple do
  @moduledoc """
  A pipe that starts inside a tuple hides what the tuple holds. The value gets its name first:

      new_socket = socket |> assign(:open?, true) |> read()
      {:noreply, new_socket}
  """

  use Credo.Check,
    base_priority: :high,
    category: :readability,
    explanations: [check: @moduledoc]

  alias Credo.{Code, IssueMeta}

  @impl true
  def run(%SourceFile{} = source_file, params) do
    issue_meta = IssueMeta.for(source_file, params)

    source_file
    |> SourceFile.source()
    |> Elixir.Code.string_to_quoted!(literal_encoder: &{:ok, {:__block__, &2, [&1]}})
    |> Code.prewalk(&found/2, [])
    |> Enum.uniq()
    |> Enum.map(fn line ->
      format_issue(issue_meta,
        message: "Name the value of this pipe on a line before the tuple.",
        trigger: "|>",
        line_no: line
      )
    end)
  end

  defp found({:__block__, _meta, [{left, right}]} = ast, lines),
    do: {ast, piped([left, right]) ++ lines}

  defp found({:{}, _meta, elements} = ast, lines), do: {ast, piped(elements) ++ lines}
  defp found(ast, lines), do: {ast, lines}

  defp piped(elements), do: for({:|>, meta, _sides} <- elements, do: meta[:line])
end
