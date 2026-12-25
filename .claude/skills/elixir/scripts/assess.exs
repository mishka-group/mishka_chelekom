defmodule ElixirQuality do
  @usage "Usage: elixir assess.exs [--json] MIX_ROOT"
  @tools ~w(credo credence dialyxir doctor excoveralls ex_doc mix_audit sobelow reach ex_slop ex_dna vibe_kit covenant stream_data propcheck hegel_elixir burnish lynx)
  @tasks ~w(format compile test test.ci test.all credo dialyzer doctor coveralls xref deps.audit hex.audit hex.outdated docs hex.build release reach.check ex_dna jido.covenant.align covenant.check test.contracts test.property test.fuzz test.authoring test.examples test.load test.peer test.bench quality ci)
  @files ~w(.formatter.exs .credo.exs .doctor.exs .reach.exs .dialyzer_ignore.exs coveralls.json mix.lock .tool-versions lean-toolchain test/test_helper.exs config/config.exs contracts/coverage.json test/contracts/coverage.json)
  @directories ~w(contracts test/contracts test/property test/property/corpus)
  @ci ".github/workflows"

  def main(["--help"]), do: IO.puts(@usage)
  def main(["--json", root]), do: run(root, :json)
  def main([root]), do: run(root, :text)
  def main(_), do: fail(@usage)

  defp fail(message) do
    IO.puts(:stderr, message)
    System.halt(2)
  end

  defp run(root, mode) do
    case read(Path.join(root, "mix.exs")) do
      {:ok, source} ->
        evidence =
          (project(source) ++ files(root) ++ workflows(root))
          |> Enum.uniq()
          |> Enum.sort_by(&{&1.source, &1.kind, &1.detail})

        report = %{
          evidence: evidence,
          configured: "unknown",
          enforced: "unknown",
          executed: "unknown",
          passed: "unknown",
          limit:
            "Static hints only. Check dynamic code, rules, CI conditions, shared workflows and run logs."
        }

        case mode do
          :json ->
            IO.puts(JSON.encode!(report))

          :text ->
            IO.puts(report.limit)
            IO.puts("Configured, enforced, executed and passed are unknown.")
            for row <- evidence, do: IO.puts("#{row.source}  #{row.kind}  #{row.detail}")
        end

      _ ->
        fail("Expected a readable regular mix.exs up to 1 MiB. " <> @usage)
    end
  end

  defp row(source, kind, detail), do: %{source: source, kind: kind, detail: detail}

  defp read(path) do
    with {:ok, %{type: :regular, size: size}} when size <= 1_048_576 <- File.lstat(path),
         {:ok, text} <- File.read(path),
         true <- String.valid?(text),
         do: {:ok, text},
         else: (_ -> :unknown)
  end

  defp files(root) do
    for {paths, type, kind} <- [
          {@files, :regular, "file"},
          {@directories, :directory, "directory"}
        ],
        path <- paths,
        present?(root, Path.split(path), type),
        do: row(path, kind, "present only")
  end

  defp present?(root, [name], type) do
    match?({:ok, %{type: ^type}}, File.lstat(Path.join(root, name)))
  end

  defp present?(root, [name | rest], type) do
    dir = Path.join(root, name)
    match_dir?(File.lstat(dir)) and present?(dir, rest, type)
  end

  defp match_dir?({:ok, %{type: :directory}}), do: true
  defp match_dir?(_), do: false

  # Keep identifiers distinct from strings. Never expand macros or load Mix.
  defp project(source) do
    opts = [static_atoms_encoder: fn name, _ -> {:ok, {:id, name}} end, emit_warnings: false]

    with {:ok, tree} <- Code.string_to_quoted(source, opts),
         [body] <- for({{:id, "defmodule"}, _, [_, [do: body]]} <- block(tree), do: body),
         defs =
           for(
             {{:id, kind}, meta, [{{:id, name}, _, args}, [{key, value}]]} <- block(body),
             kind in ["def", "defp"],
             args in [nil, []],
             key in [:do, {:id, "do"}],
             into: %{},
             do: {name, {value, "mix.exs:#{meta[:line]}"}}
           ),
         {settings, loc} when is_list(settings) <- defs["project"] do
      [row(loc, "project", "literal settings")] ++
        Enum.flat_map(settings, fn
          {{:id, key}, value} when key in ["aliases", "deps"] ->
            case value do
              {{:id, helper}, _, []} -> entries(key, defs[helper])
              _ -> entries(key, {value, loc})
            end

          {{:id, "elixir"}, v} when is_binary(v) ->
            [row(loc, "elixir", inspect(v))]

          {{:id, key}, v}
          when key in ["test_coverage", "dialyzer", "package", "apps_path", "elixirc_options"] and
                 v not in [false, nil] ->
            [row(loc, "setting", key <> " (inspect value)")]

          _ ->
            []
        end)
    else
      _ -> [row("mix.exs", "unknown", "dynamic or unsupported project syntax")]
    end
  rescue
    _ -> [row("mix.exs", "unknown", "parse failed")]
  end

  defp block({:__block__, _, items}), do: items
  defp block(item), do: [item]

  defp entries(key, {{:++, _, [left, right]}, loc}) do
    entries(key, {left, loc}) ++ entries(key, {right, loc})
  end

  defp entries(key, {items, loc}) when is_list(items) do
    Enum.flat_map(items, fn item -> entry(key, item, loc) end)
  end

  defp entries(key, _), do: [row("mix.exs", "unknown", "dynamic " <> key)]

  defp entry("deps", {:{}, _, [name, version, _]}, loc), do: entry("deps", {name, version}, loc)

  defp entry("deps", {{:id, name}, _}, loc) do
    if name in @tools, do: [row(loc, "dependency", name)], else: []
  end

  defp entry("aliases", {{:id, name}, steps}, loc) do
    Enum.flat_map(List.wrap(steps), fn
      step when is_binary(step) -> task(loc, "alias " <> inspect(name), step)
      _ -> [row(loc, "unknown", "dynamic alias " <> inspect(name))]
    end)
  end

  defp entry(key, _, loc), do: [row(loc, "unknown", "dynamic entry in " <> key)]

  defp task(loc, kind, command) do
    [command | _] = String.split(command, ~r/\s+#/, parts: 2)
    [first | _] = String.split(command, ["&&", "||", ";", "|"], parts: 2)
    advisory = command =~ ~r/\|\|\s*(true|:)\s*$/

    case String.split(first) do
      [name | args] when name in @tasks ->
        flags =
          Enum.filter(
            args,
            &(&1 in ~w(--static --no-run --list-unused-filters --strict --mute-exit-status --warnings-as-errors --check-formatted --cover --arch --smells))
          )

        limits =
          Regex.scan(
            ~r/(?:^|\s)(--(?:min-priority|max-clones) (?:low|normal|high|higher|[0-9]+))(?=\s|$)/,
            first,
            capture: :all_but_first
          )
          |> List.flatten()

        selectors =
          for arg <- args,
              [option | _] = String.split(arg, "=", parts: 2),
              option in ~w(--only --exclude --include --failed --stale --partitions --partition --shard --rerun),
              do: option

        path? = Enum.any?(args, &(&1 =~ ~r{(?:/|\.exs(?:$|:))}))

        scope =
          if String.starts_with?(name, "test") and (selectors != [] or path?),
            do: selectors ++ ["(inspect scope)"],
            else: []

        flags = flags ++ limits ++ scope
        advisory = if "--mute-exit-status" in flags or advisory, do: " (advisory)", else: ""
        [row(loc, kind, Enum.join([name | flags], " ") <> advisory)]

      _ ->
        []
    end
  end

  defp workflows(root) do
    dir = Path.join(root, @ci)

    with true <- match_dir?(File.lstat(Path.join(root, ".github"))),
         true <- match_dir?(File.lstat(dir)),
         {:ok, names} <- File.ls(dir) do
      for name <- names, String.ends_with?(name, [".yaml", ".yml"]), reduce: [] do
        acc ->
          path = Path.join(@ci, name)
          loc = if Regex.match?(~r/^[a-zA-Z0-9_.-]+$/, name), do: path, else: inspect(path)

          case read(Path.join(dir, name)) do
            {:ok, text} -> [row(loc, "file", "workflow") | hints(text, loc)] ++ acc
            _ -> [row(loc, "unknown", "skipped workflow") | acc]
          end
      end
    else
      _ -> [row(@ci, "unknown", "no readable workflow directory")]
    end
  end

  # Keep scalar contents together so text in descriptions cannot become keys.
  defp hints(text, loc) do
    text
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Stream.reject(fn {line, _} -> String.trim(line) == "" end)
    |> Stream.transform(nil, fn {line, n}, parent ->
      indent = byte_size(line) - byte_size(String.trim_leading(line))

      case parent do
        {level, start} when indent > level ->
          {[{start, line, n}], parent}

        _ ->
          block = if line =~ ~r/:\s*[|>][-+0-9]*\s*(#.*)?$/, do: {indent, n}
          {[{n, line, n}], block}
      end
    end)
    |> Enum.chunk_by(&elem(&1, 0))
    |> Enum.flat_map(fn [{_, line, n} | body] ->
      at = "#{loc}:#{n}"

      case Regex.run(~r/^\s*(?:-\s+)?(run|command|\w+_command):\s+(.+)$/, line) do
        [_, field, value] ->
          case value do
            <<style, _::binary>> when style in [?|, ?>] ->
              lines = for {_, part, i} <- body, do: {"#{loc}:#{i}", String.trim(part)}
              [row(at, "unknown", "inspect #{field} block") | commands(lines, field, style)]

            _ ->
              commands([{at, value}], field, :inline)
          end

        _ ->
          cond do
            line =~ ~r/^\s*uses:\s+\S*\.github\/workflows\// ->
              [row(at, "unknown", "shared workflow")]

            line =~ ~r/^\s*(?:-\s+)?continue-on-error:\s+true/ ->
              [row(at, "CI hint", "continue-on-error")]

            line =~ ~r/^\s*(?:-\s+)?if:\s+/ ->
              [row(at, "CI hint", "condition")]

            true ->
              []
          end
      end
    end)
  end

  # Only accept simple Mix invocations. Quoting, shell expansion and complex
  # control flow require inspection of the complete field.
  defp commands(lines, field, style) do
    parts =
      Enum.flat_map(lines, fn {at, line} ->
        [code | _] = String.split(line, ~r/\s+#/, parts: 2)

        for segment <- String.split(code, "&&"),
            String.trim(segment) != "",
            do: {at, String.trim(segment)}
      end)

    prefix = ~r/^(?:[A-Za-z_][A-Za-z_0-9]*=[a-zA-Z0-9_.\/:-]*\s+)+/

    parts =
      Enum.map(parts, fn {at, cmd} -> {at, Regex.replace(prefix, cmd, ""), cmd =~ prefix} end)

    simple = ~r/^mix\s+[a-zA-Z0-9_.-]+(?:\s+[a-zA-Z0-9_.\/=:-]+)*(?:\s*\|\|\s*(?:true|:))?$/

    folded =
      style != ?> or Enum.all?(Enum.drop(lines, -1), fn {_, s} -> String.ends_with?(s, "&&") end)

    cond do
      parts == [] ->
        []

      folded and Enum.all?(parts, fn {_, s, _} -> s =~ simple end) ->
        Enum.flat_map(parts, fn {at, cmd, env?} ->
          kind = if env?, do: "CI hint #{field} (inspect environment)", else: "CI hint " <> field
          task(at, kind, String.replace_prefix(cmd, "mix", ""))
        end)

      style == :inline ->
        [{at, s}] = lines

        if s =~ ~r/^(mix\s|\$|["']mix\s|[A-Za-z_][A-Za-z_0-9]*=)/,
          do: [row(at, "unknown", "inspect #{field} expression")],
          else: []

      true ->
        []
    end
  end
end

ElixirQuality.main(System.argv())
