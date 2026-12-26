# SPDX-FileCopyrightText: 2026 Mishka Group contributors <https://github.com/mishka-group/mishka_chelekom/graphs/contributors>
#
# SPDX-License-Identifier: Apache-2.0

for check <- ~w(pipe_in_tuple comment_in_list boolean_case),
    do: Code.require_file("#{check}.ex", __DIR__)

defmodule MishkaChelekom.Credo.ChecksTest do
  use Credo.Test.Case, async: true

  alias MishkaChelekom.Credo.{BooleanCase, CommentInList, PipeInTuple}

  setup_all do
    # `mix ci` runs `credo` in this VM first, which leaves its processes up with the application not marked started.
    case Application.ensure_all_started(:credo) do
      {:ok, _started} -> :ok
      {:error, {:credo, {{:already_started, _pid}, _start}}} -> :ok
    end
  end

  defp lines(code, check) do
    code
    |> to_source_file()
    |> run_check(check)
    |> Enum.map(& &1.line_no)
    |> Enum.sort()
  end

  test "a pipe in a tuple is found, and one in a keyword or a map is not" do
    code = ~S"""
    {:noreply, socket |> assign(a: 1) |> read()}
    {:ok, 1, list |> Enum.map(& &1)}
    run(socket, words: name |> String.trim())
    %{name: name |> String.trim()}
    {:noreply, read(socket |> assign(a: 1))}
    """

    assert lines(code, PipeInTuple) == [1, 2]
  end

  test "a comment in a list or a map is found, and a TODO is not" do
    code = ~S"""
    # over the list
    [
      # in the list
      :one,
      # TODO: goes with the next release
      :two
    ]

    %{
      one: 1,
      # in the map
      two: 2
    }

    # under it
    """

    assert lines(code, CommentInList) == [3, 11]
  end

  test "a case on a boolean is found, and one at the end of a pipe is not" do
    code = ~S"""
    case ready?() do
      true -> 1
      false -> 2
    end

    case ready?() do
      true -> 1
      _not_yet -> 2
    end

    case answer() do
      true -> 1
      {:error, _error} -> 2
    end

    list
    |> Enum.any?()
    |> case do
      true -> 1
      false -> 2
    end
    """

    assert lines(code, BooleanCase) == [1, 6]
  end
end
