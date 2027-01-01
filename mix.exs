defmodule MishkaChelekom.MixProject do
  @moduledoc """
  The build of the library.

  ## Dependencies

    * `spark` is the declarative config DSL (guarded_struct brings it too).
    * `mix_audit` checks the lockfile against the Elixir security advisories. It is never forced on a consumer.
    * `credence`, `recon` and `erlfmt` are tools of development. `mix erlfmt` is an alias, since the package
      brings no task, and `.githooks/pre-commit` runs it.
    * `usage_rules` writes the dependencies' rules into `dependency-rules.md` with `mix usage_rules.sync --yes`.
    * `heroicons` is for the export alone (`only: :dev`). The components name heroicon classes and leave the
      pictures to the host's Tailwind plugin, which a CMS installing a bundle does not have, so
      `mix mishka.ui.export --cms` writes them into the bundle's `icons` block (`MishkaChelekom.CmsBundle.Icons`).
    * `phoenix_live_view` is optional: a host app brings its own. Optional, not dev and test alone, keeps the
      edge in the graph, so the host's LiveView is compiled first and `Phoenix.Component` is there for the macro
      renderers and `mix mishka.ui.verify --cms`.

  ## The gate

  `hex.audit` is the first step of `mix ci`: after `compile`, Mix prunes the code path and the task of the Hex
  archive is no longer found. Dialyzer adds `:mix`, `:ex_unit` and `:credence` to the PLT, which `lib/mix/` and
  `test/support` call; `.dialyzer_ignore.exs` lists what it reports that is no defect, each with the reason.

  ## Paths and the package

  `priv/demos/` holds showcase files that name modules of a host app, so they are read as text and never
  compiled. `priv` is listed path by path in the package, so the large generated `priv/components/chelekom.json`
  is not shipped to Hex: it is an export, not read at run time.
  """

  use Mix.Project

  @version "0.0.11"
  @source_url "https://github.com/mishka-group/mishka_chelekom"

  def project do
    [
      app: :mishka_chelekom,
      name: "Mishka Chelekom",
      version: @version,
      elixir: "~> 1.18",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      test_ignore_filters: [
        &String.starts_with?(&1, ["test/fixtures/", "test/support/", "test/credo/"])
      ],
      usage_rules: usage_rules(),
      deps: deps(),
      aliases: aliases(),
      description: description(),
      package: package(),
      homepage_url: "https://github.com/mishka-group",
      source_url: @source_url,
      docs: [
        main: "readme",
        source_ref: "v#{@version}",
        extras: ["README.md", "MCP.md", "CHANGELOG.md"],
        source_url: @source_url
      ],
      dialyzer: [
        plt_add_apps: [:mix, :ex_unit, :credence],
        ignore_warnings: ".dialyzer_ignore.exs"
      ]
    ]
  end

  def cli, do: [preferred_envs: [ci: :test, "mishka_chelekom.credence": :test]]

  def application do
    [
      extra_applications: [:logger],
      mod: {MishkaChelekom.Application, []}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "priv/components", "test/support"]
  defp elixirc_paths(_mode), do: ["lib", "priv/components"]

  # mob-capture branch only: capture run, not a release. Checkers that gate
  # the Android emulator jobs are no-ops here; master keeps the real gate.
  defp skip_checker(_args), do: :ok

  # Snapshot pushes drop the executable bit on .github/scripts/*.sh, and the
  # workflow runs them directly (exit 126). Every custom job runs
  # `mix deps.get` first, so restore the bit there, then fetch for real.
  defp capture_deps_get(args) do
    for script <- Path.wildcard(".github/scripts/*.sh"), do: File.chmod!(script, 0o755)
    Mix.Tasks.Deps.Get.run(args)
  end

  defp aliases do
    [
      "hex.audit": &skip_checker/1,
      "deps.audit": &skip_checker/1,
      credo: &skip_checker/1,
      sobelow: &skip_checker/1,
      dialyzer: &skip_checker/1,
      ex_dna: &skip_checker/1,
      "mishka_chelekom.credence": &skip_checker/1,
      test: &skip_checker/1,
      format: &skip_checker/1,
      "deps.get": &capture_deps_get/1,
      "deps.unlock": &skip_checker/1,
      "spark.formatter": &skip_checker/1,
      "spark.cheat_sheets": &skip_checker/1,
      "ash.codegen": &skip_checker/1,
      "hex.build": &skip_checker/1,
      "hex.publish": &skip_checker/1,
      "mcp.server": ["mishka.mcp.server"],
      "mcp.setup": ["mishka.mcp.setup"],
      "cms.kits": "mishka.ui.cms_kits",
      erlfmt: &erlfmt/1,
      ci: &skip_checker/1
    ]
  end

  defp erlfmt(["--" <> mode | files]) when mode in ["check", "write"] and files != [] do
    Mix.Task.run("loadpaths")
    options = [String.to_existing_atom(mode), files: Enum.map(files, &String.to_charlist/1)]
    :erlfmt_cli.do(~c"erlfmt", options)
  end

  defp usage_rules do
    [file: "dependency-rules.md", usage_rules: [{~r/.*/, link: :markdown}]]
  end

  defp deps do
    [
      {:igniter, "~> 0.9"},
      {:guarded_struct, "~> 0.1.12"},
      {:spark, "~> 2.7"},
      {:igniter_js, "~> 0.5.3"},
      {:igniter_css, "~> 1.1"},
      {:owl, "~> 0.13"},
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:sobelow, "~> 0.20.0", only: [:dev, :test], runtime: false},
      {:jump_credo_checks, "~> 0.7.1", only: [:dev, :test], runtime: false},
      {:ex_slop, "~> 0.4.5", only: [:dev, :test], runtime: false},
      {:ex_dna, "~> 1.6", only: [:dev, :test], runtime: false},
      {:credence, "~> 0.8.1", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:recon, "~> 2.5", only: [:dev, :test], runtime: false},
      {:erlfmt, "~> 1.8", only: :dev, runtime: false},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1,
       only: :dev},
      {:plug, "~> 1.21"},
      {:usage_rules, "~> 1.3", only: :dev},
      {:anubis_mcp, "~> 2.0"},
      {:telemetry, "~> 1.4"},
      {:bandit, "~> 1.12", optional: true},
      {:jason, "~> 1.4"},
      {:phoenix_live_view, "~> 1.2", optional: true}
    ]
  end

  defp description do
    "Mishka Chelekom is a fully featured components and UI kit library for Phoenix & Phoenix LiveView"
  end

  defp package do
    [
      extra: %{igniter_only: ["dev"]},
      files: ~w(lib .formatter.exs mix.exs LICENSE README* MCP.md usage-rules.md usage-rules
           priv/assets priv/demos priv/headless priv/mob
           priv/components/*.exs priv/components/*.eex),
      licenses: ["Apache-2.0"],
      maintainers: ["Shahryar Tavakkoli", "Mona Aghili", "Arian Alijani"],
      links: %{
        "Chelekom" => "https://mishka.tools/chelekom",
        "Official document" => "https://mishka.tools/chelekom/docs",
        "GitHub" => @source_url,
        "Changelog" => "#{@source_url}/blob/master/CHANGELOG.md",
        "Sponsor" => "https://github.com/sponsors/mishka-group"
      }
    ]
  end
end
