defmodule Mix.Tasks.MishkaChelekom.Install.Docs do
  @moduledoc false

  def short_doc do
    "This task helps you easily install the Mishka Chelekom library directly using Igniter."
  end

  def example do
    """
    mix igniter.new my_app --with phx.new --install mishka_chelekom
    """
  end

  def long_doc do
    """
    #{short_doc()}

    ## Example

    ```bash
    #{example()}
    ```
    """
  end
end

if Code.ensure_loaded?(Igniter) do
  defmodule Mix.Tasks.MishkaChelekom.Install do
    @shortdoc "#{__MODULE__.Docs.short_doc()}"

    @moduledoc __MODULE__.Docs.long_doc()

    use Igniter.Mix.Task

    @impl Igniter.Mix.Task
    def info(_argv, _composing_task) do
      %Igniter.Mix.Task.Info{
        group: :mishka_chelekom,
        adds_deps: [],
        installs: [],
        example: __MODULE__.Docs.example(),
        only: [:dev],
        positional: [],
        composes: [],
        schema: [],
        defaults: [],
        aliases: [],
        required: []
      }
    end

    @impl Igniter.Mix.Task
    def igniter(igniter) do
      if Mix.env() != :test,
        do: MishkaChelekom.Generators.Core.banner(IO.ANSI.light_green(), "Install")

      igniter
      |> Igniter.compose_task("mishka.ui.gen.components", [
        "--import",
        "--helpers",
        "--global",
        "--sub"
      ])
    end
  end
else
  defmodule Mix.Tasks.MishkaChelekom.Install do
    @shortdoc "#{__MODULE__.Docs.short_doc()} | Install `igniter` to use"

    @moduledoc __MODULE__.Docs.long_doc()

    use Mix.Task

    def run(_argv) do
      Mix.shell().error("""
      The task 'mishka_chelekom.install' requires igniter. Please install igniter and try again.

      For more information, see: https://hexdocs.pm/igniter/readme.html#installation
      """)

      exit({:shutdown, 1})
    end
  end
end
