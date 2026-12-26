defmodule MishkaChelekom.Generators.Mob do
  @moduledoc """
  Turns the Mob components in `development/mob` into the `priv/mob` catalog the
  `mix mishka.ui.gen.mob` generators read.

  ## Why a converter and not hand-written templates

  `development/mob` is a real, running Mob application with a showcase and a test
  suite — it is where the components are actually exercised on a device. Keeping
  a second, hand-maintained copy under `priv/mob` would guarantee the two drift.
  So the templates are **derived**, `mix mishka.mob.sync` regenerates them, and
  the tests assert the derivation round-trips: rendered, compiled and called.

  ## What the derivation has to rewrite

  A Mob component differs from a headless one in a way that matters here: headless
  components never reference each other in code (you compose them in HEEx), while
  Mob components do — a close button *calls* an action icon. So the templates need
  the consumer's namespace, which headless templates never do:

  | Source | Template | With `--module-prefix mishka_` |
  |--------|----------|-------------------------------|
  | `defmodule MishkaMob.Components.MishkaChip` | `defmodule <%= @module %>` | `MyApp.Components.MishkaChip` |
  | `alias MishkaMob.Components.MishkaActionIcon` | `alias <%= @namespace %>.<%= @module_prefix_camel %>ActionIcon` | `alias MyApp.Components.MishkaActionIcon` |
  | `alias MishkaMob.Components.Event` | `alias <%= @namespace %>.Event` | (kit modules are never prefixed) |
  | `def action_icon(` | `def <%= @component_prefix %>action_icon(` | `def mishka_action_icon(` |

  The last row is the subtle one: prefixing a component's public function means
  every *sibling's* call to it has to move too, or the generated code compiles
  into a call that does not exist.
  """

  alias MishkaChelekom.Generators.Core

  @source_namespace "MishkaMob.Components"

  # Shared support modules. They are not Chelekom components — nobody generates
  # `event` by name — so they are vendored once by `mix mishka.ui.gen.mob.kit`
  # and are never module-prefixed, exactly like the Kit engine's modules.
  #
  # `anchored` is one of these rather than a component: it builds the `:anchored`
  # node that popover, tooltip and preview_card all place their panel in, and a
  # generated popover will not compile without it.
  @kit_modules ~w(anchored color event)

  # The `docs:` block of a catalog, in the order it is written, each fact as a
  # component that has not declared it yet reads.
  @docs_facts [stateful: false, js_module: false, js: false, accessible: false]

  @doc "The Mob application's component directory, relative to the library root."
  @spec source_dir() :: String.t()
  def source_dir, do: "development/mob/lib/mishka_mob/components"

  @doc ~s{The kit module basenames (`["anchored", "color", "event"]`).}
  @spec kit_modules() :: [String.t()]
  def kit_modules, do: @kit_modules

  @doc """
  Every `{component_name, path}` in `dir`, excluding the kit modules and any
  nested companion module (see `companions/2`).

  A component is a file named `mishka_<name>.ex` whose module is
  `MishkaMob.Components.Mishka<Name>`; `mishka_toast_queue.ex` is *not* a
  component — it defines `MishkaToast.Queue`, which belongs to `toast`.
  """
  @spec components(String.t()) :: [{String.t(), String.t()}]
  def components(dir \\ source_dir()) do
    dir
    |> Path.join("mishka_*.ex")
    |> Path.wildcard()
    |> Enum.map(fn path ->
      name = path |> Path.basename(".ex") |> String.replace_prefix("mishka_", "")
      {name, path}
    end)
    |> Enum.reject(fn {name, path} -> nested_module?(name, path) end)
    |> Enum.sort()
  end

  @doc """
  Files defining a module *nested* under `component`'s module, which have to be
  emitted into the same generated file.

  Only `toast` has one today (`MishkaToast.Queue`), but the rule is structural
  rather than a special case: a generator writes one file per component, so a
  module the component's public API refers to has to travel with it.
  """
  @spec companions(String.t(), String.t()) :: [String.t()]
  # Reads the mob component sources this library ships.
  # sobelow_skip ["Traversal.FileModule"]
  def companions(component, dir \\ source_dir()) do
    prefix = "#{@source_namespace}.Mishka#{Macro.camelize(component)}."

    dir
    |> Path.join("mishka_*.ex")
    |> Path.wildcard()
    |> Enum.filter(fn path -> String.contains?(File.read!(path), "defmodule #{prefix}") end)
    |> Enum.sort()
  end

  # Reads the mob component sources this library ships.
  # sobelow_skip ["Traversal.FileModule"]
  defp nested_module?(name, path) do
    # `mishka_toast_queue.ex` declares `...MishkaToast.Queue`, so its declared
    # module does not match the name its filename implies.
    expected = "defmodule #{@source_namespace}.Mishka#{Macro.camelize(name)} do"

    not String.contains?(File.read!(path), expected)
  end

  @doc """
  The component's public function name, or `nil` when it has none.

  `accordion` and `drawer` are composite-only — they expose `expand/3` and
  helpers but no render function — so there is nothing for `--component-prefix`
  to prefix, and pretending otherwise would emit a prefix onto a definition that
  does not exist.

      iex> MishkaChelekom.Generators.Mob.public_function("chip", "\\n  def chip(props) do")
      "chip"

      iex> MishkaChelekom.Generators.Mob.public_function("drawer", "\\n  def expand(a, b, c) do")
      nil
  """
  @spec public_function(String.t(), String.t()) :: String.t() | nil
  def public_function(component, source) do
    if String.contains?(source, "\n  def #{component}("), do: component, else: nil
  end

  @doc """
  Sibling components this source depends on, as `{module_suffix, function}` — the
  call sites `--component-prefix` has to move.

  Derived from **alias lines only**, which is the exact signal: every Mob
  component reaches a sibling through an alias, and nothing else does. Scanning
  the whole source instead picks up two things that are not dependencies and
  both bite — a moduledoc that names the component's own module (which makes it
  depend on itself, and the generator recurse forever) and prose like
  "`MishkaSelect`'s behaviour" (which yields a component named `select`'s).

      iex> MishkaChelekom.Generators.Mob.siblings("  alias MishkaMob.Components.MishkaActionIcon")
      [{"ActionIcon", "action_icon"}]

      iex> MishkaChelekom.Generators.Mob.siblings("  alias MishkaMob.Components.{Event, MishkaPill}")
      [{"Pill", "pill"}]

  A doc reference is not a dependency:

      iex> MishkaChelekom.Generators.Mob.siblings("  See `MishkaMob.Components.MishkaChip`.")
      []
  """
  @spec siblings(String.t()) :: [{String.t(), String.t()}]
  def siblings(source) do
    ~r/^\s*alias\s+#{@source_namespace}\.(?:\{([^}]*)\}|(Mishka[A-Z][A-Za-z0-9]*))/m
    |> Regex.scan(source)
    |> Enum.flat_map(fn
      [_, braced, ""] -> String.split(braced, ",")
      [_, braced] -> String.split(braced, ",")
      [_, "", single] -> [single]
    end)
    |> Enum.map(&String.trim/1)
    |> Enum.filter(&Regex.match?(~r/\AMishka[A-Z][A-Za-z0-9]*\z/, &1))
    |> Enum.map(&String.replace_prefix(&1, "Mishka", ""))
    |> Enum.uniq()
    |> Enum.map(&{&1, Macro.underscore(&1)})
    |> Enum.sort()
  end

  @doc """
  Kit modules this source needs (`["event"]`, `["color", "event"]`, …).

      iex> MishkaChelekom.Generators.Mob.kit_dependencies("alias MishkaMob.Components.{Color, Event}")
      ["color", "event"]
  """
  @spec kit_dependencies(String.t()) :: [String.t()]
  def kit_dependencies(source) do
    Enum.filter(@kit_modules, fn kit ->
      camel = Macro.camelize(kit)

      String.contains?(source, "#{@source_namespace}.#{camel}") or
        Regex.match?(~r/#{@source_namespace}\.\{[^}]*\b#{camel}\b/, source)
    end)
  end

  @doc """
  Rewrite a component's source into its EEx template.

  `opts` takes `:component` (required) and `:companions` (extra sources appended
  to the same file).
  """
  @spec templatize(String.t(), keyword()) :: String.t()
  def templatize(source, opts) do
    component = Keyword.fetch!(opts, :component)
    companion_sources = Keyword.get(opts, :companions, [])

    body =
      [source | companion_sources]
      |> Enum.map_join("\n", &rewrite(&1, component))
      |> String.trim_trailing()

    body <> "\n"
  end

  @doc """
  Rewrite a kit module (`Color`, `Event`) into its template.

  Kit modules are never module-prefixed and have no component function, so this
  is only the namespace rewrite — kept separate from `templatize/2` so that fact
  is stated rather than falling out of a name that happens not to match.
  """
  @spec templatize_kit(String.t()) :: String.t()
  def templatize_kit(source) do
    source
    |> rewrite_doc_only_references()
    |> rewrite_namespace()
    |> rewrite_bare_modules()
  end

  defp rewrite(source, component) do
    siblings = siblings(source)

    source
    |> rewrite_doc_only_references()
    |> rewrite_defmodule(component)
    |> rewrite_namespace()
    |> rewrite_bare_modules()
    |> rewrite_own_function(component, public_function(component, source))
    |> rewrite_sibling_calls(siblings)
  end

  # `MishkaMob.App` is this repo's demo application, which a consumer does not
  # have. It only ever appears in prose, so it becomes prose.
  defp rewrite_doc_only_references(source) do
    String.replace(source, "`MishkaMob.App.on_start/0`", "your app's `on_start/0`")
  end

  # Done before the generic namespace pass so the component's own defmodule
  # picks up `@module` (which carries any custom `--module`) rather than being
  # rebuilt from the namespace.
  defp rewrite_defmodule(source, component) do
    String.replace(
      source,
      "defmodule #{@source_namespace}.Mishka#{Macro.camelize(component)} do",
      "defmodule <%= @module %> do"
    )
  end

  defp rewrite_namespace(source) do
    source
    |> String.replace(
      "#{@source_namespace}.Mishka",
      "<%= @namespace %>.<%= @module_prefix_camel %>"
    )
    |> String.replace("#{@source_namespace}.", "<%= @namespace %>.")
  end

  # Alias-local names (`MishkaActionIcon.action_icon(...)`) and any remaining
  # bare reference. `MishkaMob` is already gone by here.
  #
  # Composite tags in the docs (`<MishkaCloseButton />`) are rewritten too, and
  # deliberately: the tag follows the module prefix, exactly like every other
  # generated name. A run with `--module-prefix acme_` registers
  # `:acme_close_button` and its docs have to say `<AcmeCloseButton />`; a run
  # with no prefix registers `:close_button` and says `<CloseButton />`.
  defp rewrite_bare_modules(source) do
    String.replace(source, ~r/\bMishka([A-Z][A-Za-z0-9]*)/, "<%= @module_prefix_camel %>\\1")
  end

  defp rewrite_own_function(source, _component, nil), do: source

  defp rewrite_own_function(source, _component, function) do
    # Every occurrence, not just the definition: `def close_button`, its `@spec`,
    # the `do: close_button(...)` in expand/3 and the examples in @doc all name
    # the same function, and a prefix that moves the definition but not the
    # self-call generates a module that does not compile.
    String.replace(
      source,
      ~r/(?<![\w.:])#{function}\(/,
      "<%= @component_prefix %>#{function}("
    )
  end

  # The half that is easy to forget: prefixing a public function also moves
  # every sibling's call to it.
  defp rewrite_sibling_calls(source, siblings) do
    Enum.reduce(siblings, source, fn {_suffix, function}, acc ->
      String.replace(acc, ".#{function}(", ".<%= @component_prefix %>#{function}(")
    end)
  end

  @doc """
  Build the `.exs` catalog for a component.

  `composite_tag` is the **unprefixed** base. The tag an app actually registers
  is the run's module prefix plus this — `:chip`, `:mishka_chip`, `:acme_chip` —
  and the catalog is written once at sync time, long before any prefix is known.

  `category` and `doc_url` are lifted from the matching headless catalog when one
  exists, so the two layers cannot describe the same component differently.

  `docs` is the `docs:` block, the facts the component's docs page shows as
  badges. They are declared by hand, never derived, so pass the ones its catalog
  already holds (`declared_docs/1`) and a sync keeps them; a fact not passed is
  written `false`, which a new component's author then corrects.
  """
  @spec catalog(String.t(), keyword()) :: String.t()
  def catalog(component, opts) do
    necessary = Keyword.get(opts, :necessary, [])
    kit = Keyword.get(opts, :kit, [])
    function = Keyword.get(opts, :function)
    declared = Keyword.get(opts, :docs, [])
    {category, doc_url} = headless_metadata(component)

    docs =
      Enum.map_join(@docs_facts, ",\n", fn {fact, default} ->
        "      #{fact}: #{inspect(Keyword.get(declared, fact, default))}"
      end)

    """
    [
      #{component}: [
        name: "#{component}",
        category: "#{category}",
        doc_url: "#{doc_url}",
        args: [type: ["#{component}"], only: ["#{component}"], helpers: [], module: ""],
        optional: [],
        necessary: #{inspect(necessary)},
        scripts: [],
        mob: [
          composite_tag: "#{component}",
          function: #{inspect(function)},
          kit: #{inspect(kit)}
        ],
        docs: [
    #{docs}
        ]
      ]
    ]
    """
  end

  @doc """
  The `docs:` block `priv/mob/<component>.exs` declares, `[]` when there is no
  such catalog yet or it declares none.
  """
  @spec declared_docs(String.t()) :: keyword()
  # A component name given on the command line, made an atom only once its catalog file exists in the library's priv.
  # sobelow_skip ["DOS.StringToAtom"]
  def declared_docs(component) do
    path = Core.lib_priv("mob/#{component}.exs")

    with true <- File.exists?(path),
         config when is_list(config) <- Config.Reader.read!(path)[String.to_atom(component)],
         docs when is_list(docs) <- Keyword.get(config, :docs) do
      docs
    else
      _ -> []
    end
  end

  @doc """
  The docs URL for a Mob component.

  Derived, not lifted. The headless catalog's own `doc_url` points at the
  headless page, and copying it sent every Mob component's docs link to the web
  component's page — a different layer with a different API. It is also spelt
  inconsistently upstream (25 of 35 multi-word slugs use underscores where the
  site uses hyphens), so deriving fixes both at once.

      iex> MishkaChelekom.Generators.Mob.doc_url("collapsible")
      "https://mishka.tools/chelekom/docs/mob/collapsible"

      iex> MishkaChelekom.Generators.Mob.doc_url("action_icon")
      "https://mishka.tools/chelekom/docs/mob/action-icon"
  """
  @spec doc_url(String.t()) :: String.t()
  def doc_url(component) do
    "https://mishka.tools/chelekom/docs/mob/" <> String.replace(component, "_", "-")
  end

  @doc """
  Components the matching headless catalog declares as `necessary`.

  This is the half `siblings/1` cannot see. A sibling reached through an `alias`
  is visible in the source; one supplied by the caller as **children** is not —
  `tree_select` renders whatever tree you hand it and never names the module, so
  the alias scan finds nothing and the generator never offers to build the tree
  it cannot work without.

  The headless catalog is where that relationship is already stated by hand, and
  it is stated sparingly — exactly one component declares it — so unioning the
  two is precise rather than a guess. A `select` needs no `check` component
  because a tick is a glyph, not a component, and nothing declares it.

      iex> MishkaChelekom.Generators.Mob.declared_dependencies("tree_select")
      ["tree"]

      iex> MishkaChelekom.Generators.Mob.declared_dependencies("select")
      []
  """
  @spec declared_dependencies(String.t()) :: [String.t()]
  def declared_dependencies(component) do
    case headless_config(component) do
      nil -> []
      config -> config |> Keyword.get(:necessary, []) |> Enum.map(&to_string/1)
    end
  end

  # A component with no web counterpart still needs a real bucket. Falling back
  # to "mob" put Skeleton in a category of one, which is the same defect as the
  # gallery's singular "Overlay" — a heading with nothing under it.
  # Components with no headless web counterpart, and the category the gallery
  # files them under. The Mob-only set is not a weaker one: a heatmap of days is
  # a native shape whose web sibling would be a different component entirely.
  @mob_only_categories %{"skeleton" => "feedback", "heatmap" => "data display"}

  defp headless_metadata(component) do
    category =
      case headless_config(component) do
        nil -> Map.get(@mob_only_categories, component, "mob")
        config -> Keyword.get(config, :category, "mob")
      end

    {category, doc_url(component)}
  end

  # Core.lib_priv/1 resolves via :code.priv_dir/1, which is correct for a hex
  # dep, a path dep and an umbrella alike; File.cwd!() is only right when the
  # task happens to be run from the library root.
  # A component name given on the command line, made an atom only once its catalog file exists in the library's priv.
  # sobelow_skip ["DOS.StringToAtom"]
  defp headless_config(component) do
    path = Core.lib_priv("headless/#{component}.exs")

    with true <- File.exists?(path),
         config when is_list(config) <- Config.Reader.read!(path)[String.to_atom(component)] do
      config
    else
      _ -> nil
    end
  end

  @doc """
  The EEx assigns a Mob template is rendered with.

    * `:module` — this component's module
    * `:namespace` — where the generated components live (`MyApp.Components`)
    * `:module_prefix_camel` — `""` or e.g. `"Mishka"`
    * `:component_prefix` — `""` or e.g. `"mishka_"`

  `component_prefix` is normalised to `""` rather than left `nil`, because a nil
  interpolates as empty in EEx but raises the moment anything calls a String
  function on it.
  """
  @spec eex_assigns(module(), module(), keyword()) :: keyword()
  def eex_assigns(module, namespace, opts \\ []) do
    [
      module: module,
      namespace: namespace,
      module_prefix_camel: opts[:module_prefix_camel] || "",
      component_prefix: opts[:component_prefix] || ""
    ]
  end
end
