defmodule MishkaChelekom.CmsBundleExporterTest do
  @moduledoc """
  Comprehensive coverage of the v3 converter pipeline.

  Two layers:

    1. **Direct unit tests on `convert/5`** — reads raw `.exs+.eex`
       sources from `test/fixtures/cms_bundle/*` and asserts the v3
       JSON shape feature-by-feature.
    2. **HEEx tag rewriter unit tests** — exercises edge cases
       (strings, comments, EEx blocks, no-curly regions, non-sibling
       names that must be preserved).
  """

  use ExUnit.Case, async: true
  alias MishkaChelekom.CmsBundle.Heex, as: HeexTagRewriter
  alias MishkaChelekom.CmsBundleExporter

  doctest MishkaChelekom.CmsBundleExporter

  @moduletag :unit

  @fixture_dir Path.expand("../fixtures/cms_bundle", __DIR__)

  setup_all do
    button_exs = File.read!(Path.join(@fixture_dir, "sample_button.exs"))
    button_eex = File.read!(Path.join(@fixture_dir, "sample_button.eex"))
    card_exs = File.read!(Path.join(@fixture_dir, "sample_card.exs"))
    card_eex = File.read!(Path.join(@fixture_dir, "sample_card.eex"))
    widget_exs = File.read!(Path.join(@fixture_dir, "sample_widget.exs"))
    widget_eex = File.read!(Path.join(@fixture_dir, "sample_widget.eex"))
    field_exs = File.read!(Path.join(@fixture_dir, "sample_field.exs"))
    field_eex = File.read!(Path.join(@fixture_dir, "sample_field.eex"))
    live_exs = File.read!(Path.join(@fixture_dir, "sample_live_counter.exs"))
    live_eex = File.read!(Path.join(@fixture_dir, "sample_live_counter.eex"))

    {:ok,
     button_exs: button_exs,
     button_eex: button_eex,
     card_exs: card_exs,
     card_eex: card_eex,
     widget_exs: widget_exs,
     widget_eex: widget_eex,
     field_exs: field_exs,
     field_eex: field_eex,
     live_exs: live_exs,
     live_eex: live_eex}
  end

  defp by_name(components, name), do: Enum.find(components, &(&1["name"] == name))

  # A minimal `.exs` for the refusal cases, whose `.eex` is written inline beside each one.
  defp live_exs(extra \\ "stateful: true") do
    """
    [sample_bad: [name: "sample_bad", category: "general", #{extra}, args: [], necessary: []]]
    """
  end

  defp all_wildcard_args?(args) do
    case String.split(args || "", " when ", parts: 2) do
      [head] ->
        head
        |> String.split(",")
        |> Enum.map(&String.trim/1)
        |> Enum.all?(&String.starts_with?(&1, "_"))

      _ ->
        false
    end
  end

  describe "convert/5 — total catch-all for trimmable dispatchers" do
    # A real component (priv/components) uses Chelekom's `is_binary/1` fallback, which does NOT cover a
    # `nil` first arg — so when the MishkaCMS installer trims a variant/color clause, a render can crash
    # (FunctionClauseError). The exporter must append a true `_, _` total catch-all to every narrowable
    # dispatcher so the component stays renderable even when trimmed.
    test "every narrowable dispatcher of a real component ends in a `_, …` total catch-all" do
      exs = File.read!(Application.app_dir(:mishka_chelekom, "priv/components/progress.exs"))
      eex = File.read!(Application.app_dir(:mishka_chelekom, "priv/components/progress.eex"))

      {:ok, %{components: cps}} = CmsBundleExporter.convert(exs, eex, "chelekom", "1.0")

      dispatchers =
        for c <- cps,
            {name, clauses} <- Enum.group_by(c["helpers"] || [], & &1["name"]),
            Enum.count_until(clauses, 2) > 1,
            Enum.any?(clauses, &(&1["discriminators"] not in [nil, []])) do
          {c["name"], name, Enum.any?(clauses, &all_wildcard_args?(&1["args"]))}
        end

      # progress genuinely has narrowable dispatchers (color_variant, size_class, …).
      assert dispatchers != []

      # and EVERY one now ends in a total catch-all (added by the exporter — the source has none).
      missing = for {comp, fname, false} <- dispatchers, do: "#{comp}.#{fname}"
      assert missing == [], "dispatchers missing a total catch-all: #{inspect(missing)}"
    end
  end

  describe "convert/5 — telemetry" do
    test "one span names the kit, the version and the outcome", %{button_exs: e, button_eex: t} do
      stop = [:mishka_chelekom, :export, :component, :stop]
      ref = :telemetry_test.attach_event_handlers(self(), [stop])

      {:ok, _} = CmsBundleExporter.convert(e, t, "telemetry_ok", "1.0")
      {:error, _} = CmsBundleExporter.convert("nonsense(", t, "telemetry_error", "1.0")

      assert_received {^stop, ^ref, %{duration: _},
                       %{kit: "telemetry_ok", version: "1.0", outcome: :ok}}

      assert_received {^stop, ^ref, %{duration: _}, %{kit: "telemetry_error", outcome: :error}}

      :telemetry.detach(ref)
    end
  end

  ## ─── Top-level shape ────────────────────────────────────────────────

  describe "convert/5 — top-level shape" do
    test "returns {:ok, %{components, scripts}}", %{button_exs: e, button_eex: t} do
      assert {:ok, %{components: cps, scripts: ss}} =
               CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert Enum.map(cps, & &1["name"]) == ["kit-sample-button", "kit-sample-button-link"]
      assert ss == []
    end

    test "every component has the v3 final-form keys", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      required_keys = ~w(name site_id active format priority permissions examples
                         template body attrs slots helpers extra)

      for c <- cps, key <- required_keys do
        assert Map.has_key?(c, key), "missing key #{key} on #{c["name"]}"
      end
    end

    test "site_id is null at conversion time", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      Enum.each(cps, fn c -> assert c["site_id"] == nil end)
    end
  end

  ## ─── type + dependencies (MishkaCMS Component columns) ───────────────

  describe "convert/5 — type + dependencies" do
    test "type comes from the .exs `category`", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      assert cps != []
      Enum.each(cps, fn c -> assert c["type"] == "general" end)
    end

    test "dependencies = `necessary` siblings prefixed with the kit name",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      Enum.each(cps, fn c ->
        # fixture `necessary: ["icon"]` -> "kit-icon"
        assert "kit-icon" in c["dependencies"]
      end)
    end

    test "every component carries the type + dependencies keys", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      Enum.each(cps, fn c ->
        assert Map.has_key?(c, "type")
        assert c["dependencies"] == ["kit-icon"]
      end)
    end
  end

  ## ─── Per-public-function emission ───────────────────────────────────

  describe "convert/5 — per-public-fn emission" do
    test "sample_button (2 public defs) → 2 component entries",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      names = Enum.map(cps, & &1["name"]) |> Enum.sort()
      assert names == ["kit-sample-button", "kit-sample-button-link"]
    end

    test "sample_card (2 public defs) → 2 component entries",
         %{card_exs: e, card_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      names = Enum.map(cps, & &1["name"]) |> Enum.sort()
      assert names == ["kit-sample-card", "kit-sample-card-title"]
    end
  end

  ## ─── Slug rewriting ─────────────────────────────────────────────────

  describe "convert/5 — name slugging" do
    test "underscores → hyphens, prefixed with kit name",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      assert by_name(cps, "kit-sample-button-link")
      refute by_name(cps, "kit-sample_button_link")
    end
  end

  ## ─── Sibling cross-call rewrite ────────────────────────────────────

  describe "convert/5 — sibling rewrite" do
    test "card calling sample_card_title gets <.component component_name=...>",
         %{card_exs: e, card_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      card = by_name(cps, "kit-sample-card")

      assert String.contains?(
               card["template"],
               ~s|<.component component_name="kit-sample-card-title"|
             )

      refute String.contains?(card["template"], "<.sample_card_title")
    end

    test "private defp calls remain bare (in helpers list)",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      # sample_button_indicator is defp → goes to helpers, NOT rewritten
      assert String.contains?(btn["template"], "<.sample_button_indicator")
      helper_names = Enum.map(btn["helpers"], & &1["name"])
      assert "sample_button_indicator" in helper_names
    end

    test "a file's own defp wins over another file's public function of the same name" do
      exs = """
      [sample_text: [name: "sample_text", category: "forms", args: [], necessary: []]]
      """

      eex = """
      defmodule <%= @module %> do
        use Phoenix.Component

        attr :label, :string, default: nil
        attr :label_class, :string, default: nil
        attr :errors, :list, default: []

        def sample_text(assigns) do
          ~H\"\"\"
          <div>
            <.label :if={@label} class={@label_class}>{@label}</.label>
            <.error :for={msg <- @errors}>{msg}</.error>
            <.icon name="hero-x-mark" />
          </div>
          \"\"\"
        end

        attr :class, :any, default: nil
        slot :inner_block, required: true

        defp label(assigns) do
          ~H\"\"\"
          <label class={["font-semibold", @class]}>{render_slot(@inner_block)}</label>
          \"\"\"
        end
      end
      """

      {:ok, %{components: [text]}} =
        CmsBundleExporter.convert(exs, eex, "kit", "1.0",
          extra_siblings: MapSet.new(["label", "error", "icon"])
        )

      assert text["template"] =~ "<.label :if={@label} class={@label_class}>"
      refute text["template"] =~ ~s|component_name="kit-label"|
      assert text["template"] =~ ~s|<.component component_name="kit-error"|
      assert text["template"] =~ ~s|<.component component_name="kit-icon"|
      assert "label" in Enum.map(text["helpers"], & &1["name"])
    end

    test "a global's include list built from a module attribute ships every word" do
      exs = """
      [sample_dot: [name: "sample_dot", category: "general", args: [], necessary: []]]
      """

      eex = """
      defmodule <%= @module %> do
        use Phoenix.Component

        @positions ["top_left", "bottom_right"]

        attr :rest, :global, include: ~w(pinging circle) ++ @positions ++ ["disabled"]

        def sample_dot(assigns) do
          ~H\"\"\"
          <span {@rest}></span>
          \"\"\"
        end

        attr :other, :global, include: @positions

        def sample_dot_two(assigns) do
          ~H\"\"\"
          <span {@other}></span>
          \"\"\"
        end
      end
      """

      {:ok, %{components: cps}} = CmsBundleExporter.convert(exs, eex, "kit", "1.0")

      include = fn component, name ->
        get_in(Enum.find(by_name(cps, component)["attrs"], &(&1["name"] == name)), [
          "opts",
          "include"
        ])
      end

      assert include.("kit-sample-dot", "rest") ==
               ["pinging", "circle", "top_left", "bottom_right", "disabled"]

      assert include.("kit-sample-dot-two", "other") == ["top_left", "bottom_right"]
    end
  end

  ## ─── Module-aliased attr type resolution ────────────────────────────

  describe "convert/5 — module-aliased attrs" do
    test "attr :on_click, JS resolves to full Phoenix.LiveView.JS path",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")
      on_click = Enum.find(btn["attrs"], &(&1["name"] == "on_click"))

      assert on_click["type"] == "struct"
      assert on_click["struct_name"] == "Phoenix.LiveView.JS"
    end
  end

  ## ─── Unparseable defaults ───────────────────────────────────────────

  describe "convert/5 — drop unrepresentable defaults" do
    test "default: %JS{} is dropped (no default key on the attr)",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")
      on_click = Enum.find(btn["attrs"], &(&1["name"] == "on_click"))

      refute Map.has_key?(on_click["opts"], "default")
    end
  end

  describe "convert/5 — defaults written as a module attribute or a word list" do
    # A default that names a module attribute is that attribute's value, and `~w(...)` is the list
    # of words it spells: exported as calls, neither reached the bundle, and a CMS drawing the
    # component without them handed its body `nil`.
    test "are exported as the values they are", %{widget_exs: e} do
      eex = ~S'''
      defmodule <%= @module %> do
        use Phoenix.Component

        @month_names ~w(January February)

        attr :month_names, :list, default: @month_names
        attr :units, :list, default: ~w(days hours)
        attr :side, :string, default: "top", values: ~w(top bottom)
        attr :unknown, :list, default: @not_defined_here
        attr :rest, :global, include: ~w(form list)

        def sample_widget(assigns) do
          ~H"""
          <div {@rest}>{Enum.join(@month_names ++ @units, " ")}</div>
          """
        end
      end
      '''

      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, eex, "kit", "1.0")
      opts = Map.new(by_name(cps, "kit-sample-widget")["attrs"], &{&1["name"], &1["opts"]})

      assert opts["month_names"]["default"] == ["January", "February"]
      assert opts["units"]["default"] == ["days", "hours"]
      assert opts["side"]["values"] == ["top", "bottom"]
      assert opts["rest"]["include"] == ["form", "list"]
      refute Map.has_key?(opts["unknown"], "default")
    end

    test "a module attribute is exported as its words, or named when JSON cannot carry it",
         %{widget_exs: e} do
      eex = ~S'''
      defmodule <%= @module %> do
        use Phoenix.Component

        @sides ~w(top bottom)
        @sizes [{"days", 86_400}]

        attr :rest, :global

        def sample_widget(assigns) do
          ~H"""
          <div {@rest} />
          """
        end
      end
      '''

      log =
        ExUnit.CaptureLog.capture_log(fn ->
          {:ok, %{components: cps}} = CmsBundleExporter.convert(e, eex, "kit", "1.0")

          send(
            self(),
            {:attributes, by_name(cps, "kit-sample-widget")["extra"]["module_attributes"]}
          )
        end)

      assert_received {:attributes, attributes}
      assert %{"name" => "sides", "value" => ["top", "bottom"]} in attributes
      refute Enum.any?(attributes, &(&1["name"] == "sizes"))
      assert log =~ "@sizes"
    end
  end

  ## ─── Helpers extraction ─────────────────────────────────────────────

  describe "convert/5 — helpers" do
    test "all defps extracted (gated + multi-line + catch-all)",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")
      cv = Enum.filter(btn["helpers"], &(&1["name"] == "color_variant"))

      args = Enum.map(cv, & &1["args"])
      assert ~S|"default", "primary"| in args
      assert ~S|"default", "danger"| in args
      assert ~S|"outline", "primary"| in args
      assert "%{a: 1} = _multi_line_pattern_match" in args
      assert "_, _" in args
    end

    test "every helper.code parses as valid Elixir",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      for h <- btn["helpers"] do
        full = "def #{h["name"]}(#{h["args"]}) do\n#{h["code"]}\nend"

        assert {:ok, _} = Code.string_to_quoted(full),
               "helper #{h["name"]}(#{h["args"]}) failed to parse"
      end
    end

    test "every helper has non-empty args and code",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      for h <- btn["helpers"] do
        refute h["args"] in [nil, ""], "blank args on #{h["name"]}"
        refute h["code"] in [nil, ""], "blank code on #{h["name"]}"
      end
    end

    test "a zero-arity helper exports the same with or without parentheses" do
      exs = """
      [sample_zero: [name: "sample_zero", category: "general", args: [], necessary: []]]
      """

      helpers = fn head ->
        eex = """
        defmodule <%= @module %> do
          use Phoenix.Component

          def sample_zero(assigns), do: ~H"<div class={classes()}></div>"

          #{head}
            ["flex"]
          end
        end
        """

        {:ok, %{components: [cp]}} = CmsBundleExporter.convert(exs, eex, "kit", "1.0")
        cp["helpers"]
      end

      assert [%{"name" => "classes", "args" => "", "code" => ~s(["flex"])}] =
               helpers.("defp classes do")

      assert helpers.("defp classes do") == helpers.("defp classes() do")
    end
  end

  ## ─── The bridge clause between a Phoenix form and a kit ────────────

  # The clause that turns a `%Phoenix.HTML.FormField{}` into `name`, `value`, `id` and translated
  # errors is the whole bridge between a Phoenix form and this kit. Shipped as an ordinary helper it
  # lands on the module under a name nothing calls, and `field={@form[:x]}` falls through to a clause
  # reading `@name`, which raises `(KeyError) key :name not found` on the visitor's page. It is
  # recognised by SHAPE, and `assigns = %{field: ...}` is the same shape as `%{field: ...} = assigns`
  # — Elixir accepts either order, so an exporter that reads only one of them ships dead code again
  # for a kit whose only difference is which side of the match the author wrote first.
  describe "convert/5 — a delegating clause, whichever way round the match is written" do
    test "ships as a real clause and not as a helper", %{field_exs: e, field_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      field = by_name(cps, "kit-sample-field")

      assert [bridge] = Enum.filter(field["extra"]["clauses"], & &1["delegates"])
      assert bridge["match"] =~ "Phoenix.HTML.FormField"
      refute "sample_field" in Enum.map(field["helpers"], & &1["name"])
    end

    test "with its trailing self-call removed, so the body IS the normalised assigns",
         %{field_exs: e, field_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      field = by_name(cps, "kit-sample-field")

      assert [bridge] = Enum.filter(field["extra"]["clauses"], & &1["delegates"])
      assert bridge["body"] =~ "assign_new(:name"
      refute bridge["body"] =~ "|> sample_field()"
      assert bridge["template"] == nil
    end
  end

  ## ─── Declared option lists ─────────────────────────────────────────

  describe "convert/5 — attribute values from the component config" do
    # The config already says what each axis accepts. Throwing it away left the consumer to recover
    # the same lists from the `<%= if %>` gating, which is lossy: alert's fourteen colours came back
    # as eleven.
    test "an axis in `args` becomes the attribute's own `values`", %{
      button_exs: e,
      button_eex: t
    } do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      variant = Enum.find(btn["attrs"], &(&1["name"] == "variant"))
      color = Enum.find(btn["attrs"], &(&1["name"] == "color"))

      assert variant["opts"]["values"] == ["default", "outline"]
      assert color["opts"]["values"] == ["primary", "danger"]
    end

    test "an attribute the config says nothing about keeps its opts unchanged", %{
      button_exs: e,
      button_eex: t
    } do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      id = Enum.find(btn["attrs"], &(&1["name"] == "id"))

      refute Map.has_key?(id["opts"], "values")
    end

    # `attr :rounded, :string, values: [...], default: ""` does not compile — Phoenix requires the
    # default to be one of the values, and several components declare `""` to mean "unset" while
    # their config lists only real sizes. A bundle whose components cannot be compiled is worse than
    # one that says less about them.
    test "a list that would contradict the attribute's own default is not attached", %{
      widget_exs: e,
      widget_eex: t
    } do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      widget = by_name(cps, "kit-sample-widget")

      rounded = Enum.find(widget["attrs"], &(&1["name"] == "rounded"))
      size = Enum.find(widget["attrs"], &(&1["name"] == "size"))

      refute Map.has_key?(rounded["opts"], "values")
      # …while a sibling whose default IS in its list keeps it.
      assert size["opts"]["values"] == ["small", "large"]
    end

    # `doc_url` and the category are the only human-facing identity the kit has, and the CMS bundle
    # carried neither — a palette could not say what a component is for or link to its docs.
    test "the component carries its docs URL and category", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      assert btn["extra"]["doc_url"]
      assert btn["type"] != ""
    end
  end

  ## ─── What each attribute accepts ──────────────────────────────────

  describe "convert/5 — what each attribute accepts" do
    setup do
      exs = File.read!(Path.join(@fixture_dir, "sample_notice.exs"))
      eex = File.read!(Path.join(@fixture_dir, "sample_notice.eex"))
      {:ok, %{components: cps}} = CmsBundleExporter.convert(exs, eex, "kit", "1.0")

      {:ok,
       notice: by_name(cps, "kit-sample-notice"), button: by_name(cps, "kit-sample-notice-button")}
    end

    defp opts(component, name),
      do: Enum.find(component["attrs"], &(&1["name"] == name))["opts"]

    # `size_class(params, :text) when is_binary(params)` takes any class: `size="py-1 px-2"` is as
    # valid as `size="small"`, so the list is shipped as Phoenix's non-exhaustive `examples`.
    test "an attribute whose helpers all end in a catch-all `is_binary` clause ships `examples`",
         %{notice: notice} do
      assert opts(notice, "size")["examples"] == ["small", "large"]
      refute Map.has_key?(opts(notice, "size"), "values")

      assert opts(notice, "variant")["examples"] == ["default", "outline"]
      refute Map.has_key?(opts(notice, "variant"), "values")
    end

    # `examples` has no rule about the default, so an open attribute whose default is `""` keeps a
    # list a closed one would have to drop.
    test "an open attribute keeps its list whatever its default", %{notice: notice} do
      assert opts(notice, "rounded")["default"] == ""
      assert opts(notice, "rounded")["examples"] == ["small", "large"]
    end

    test "an attribute a helper without a catch-all also reads stays closed", %{button: button} do
      assert opts(button, "size")["values"] == ["small", "large"]
      refute Map.has_key?(opts(button, "size"), "examples")
    end

    # `sample_notice_button` never reads the `padding` it is handed, so `padding_size/1` alone
    # decides, and it takes any class string.
    test "an attribute handed on to another component is read where that component reads it",
         %{notice: notice} do
      assert opts(notice, "padding")["examples"] == ["small", "large"]
      refute Map.has_key?(opts(notice, "padding"), "values")
    end

    # `kind` is named for no axis, but every clause matching on its position sits inside an
    # `<%= if … in @color %>`, so it takes the colours — the reason `kind="danger"` drew nothing.
    test "an attribute in a position an axis gates takes that axis's values", %{notice: notice} do
      assert opts(notice, "kind")["values"] == ["primary", "danger", "natural"]
    end

    # `type` and `only` choose which functions the generator writes; they are no attribute's list.
    test "the generator's function list reaches no attribute", %{button: button} do
      refute Map.has_key?(opts(button, "type"), "values")
      refute Map.has_key?(opts(button, "type"), "examples")
    end

    test "a `values:` the template declares is kept as it is", %{notice: notice} do
      assert opts(notice, "tone")["values"] == ["soft", "loud"]
      refute Map.has_key?(opts(notice, "tone"), "examples")
    end
  end

  ## ─── Discriminators ────────────────────────────────────────────────

  describe "convert/5 — discriminators" do
    test "every helper carries a discriminators field (list, possibly empty)",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      for h <- btn["helpers"] do
        assert is_list(h["discriminators"]),
               "helper #{h["name"]}(#{h["args"]}) missing discriminators field"
      end
    end

    test "wrapped defps get axis-value clauses extracted from `<%= if %>` chain",
         %{button_exs: e, button_eex: t} do
      # The fixture wraps `defp color_variant("default", "primary")`
      # in nested ifs:
      #   <%= if is_nil(@variant) or "default" in @variant do %>
      #     <%= if is_nil(@color) or "primary" in @color do %>
      #
      # Both `is_nil` branches are no-ops for filtering — only the
      # value side contributes. Discriminators must capture both axes.
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      cv =
        Enum.find(btn["helpers"], fn h ->
          h["name"] == "color_variant" and h["args"] == "\"default\", \"primary\""
        end)

      axes = cv["discriminators"] |> Enum.map(& &1["axis"]) |> Enum.sort()
      assert axes == ["color", "variant"]

      variant = Enum.find(cv["discriminators"], &(&1["axis"] == "variant"))
      color = Enum.find(cv["discriminators"], &(&1["axis"] == "color"))
      assert variant["values"] == ["default"]
      assert color["values"] == ["primary"]
    end

    # A clause with a `when` guard is indexed by a key that includes the guard, because that is what
    # the exporter writes into the clause's `args`. Stripping it produced a key that could never
    # match, and every guarded clause in the kit — 867 of them — shipped with no discriminators, so
    # a consumer building a picker saw a free-text box where a six-value list exists.
    test "a guarded clause keeps its discriminators", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      guarded =
        Enum.find(btn["helpers"], fn h ->
          h["name"] == "color_variant" and String.contains?(h["args"] || "", "when")
        end)

      assert guarded, "the fixture should carry a guarded color_variant clause"

      axes = guarded["discriminators"] |> Enum.map(& &1["axis"]) |> Enum.sort()
      assert axes == ["color", "variant"]

      variant = Enum.find(guarded["discriminators"], &(&1["axis"] == "variant"))
      assert variant["values"] == ["bordered"]
    end

    test "catch-all + non-literal helpers get empty discriminators",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      catch_all = Enum.find(btn["helpers"], &(&1["args"] == "_, _"))
      assert catch_all["discriminators"] == []

      assigns_helper =
        Enum.find(btn["helpers"], &(&1["name"] == "sample_button_indicator"))

      assert assigns_helper["discriminators"] == []
    end

    test "different argument patterns of the same helper get distinct discriminators",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      cvs = Enum.filter(btn["helpers"], &(&1["name"] == "color_variant"))

      by_args =
        Map.new(cvs, fn h ->
          axes = h["discriminators"] |> Enum.map(&{&1["axis"], &1["values"]}) |> Enum.sort()
          {h["args"], axes}
        end)

      assert by_args["\"default\", \"primary\""] ==
               [{"color", ["primary"]}, {"variant", ["default"]}]

      assert by_args["\"default\", \"danger\""] ==
               [{"color", ["danger"]}, {"variant", ["default"]}]

      assert by_args["\"outline\", \"primary\""] ==
               [{"color", ["primary"]}, {"variant", ["outline"]}]
    end
  end

  ## ─── Module attributes ─────────────────────────────────────────────

  describe "convert/5 — module attributes" do
    test "@indicator_positions captured in extra.module_attributes",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      attrs = btn["extra"]["module_attributes"]
      assert [%{"name" => "indicator_positions", "value" => positions}] = attrs
      assert "left" in positions
      assert "right" in positions
    end
  end

  ## ─── Prelude / Tier-1 dedup ─────────────────────────────────────────

  describe "convert/5 — prelude" do
    test "Tier-1 (Phoenix.Component, Phoenix.LiveView.JS, Gettext, ...) stripped",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      btn = by_name(cps, "kit-sample-button")

      pre = btn["extra"]["prelude"]

      if pre do
        refute pre =~ "use Phoenix.Component"
        refute pre =~ "alias Phoenix.LiveView.JS"
        refute pre =~ "use Gettext"
      end
    end
  end

  ## ─── Attr/slot association ─────────────────────────────────────────

  describe "convert/5 — attr/slot association" do
    test "attrs declared between two defs belong to the SECOND def",
         %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      btn = by_name(cps, "kit-sample-button")
      btn_link = by_name(cps, "kit-sample-button-link")

      btn_attrs = Enum.map(btn["attrs"], & &1["name"]) |> MapSet.new()
      link_attrs = Enum.map(btn_link["attrs"], & &1["name"]) |> MapSet.new()

      # `href` is declared right before def sample_button_link
      assert MapSet.member?(link_attrs, "href")
      refute MapSet.member?(btn_attrs, "href")
    end

    test "slots assigned to the right def", %{card_exs: e, card_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      card = by_name(cps, "kit-sample-card")
      title = by_name(cps, "kit-sample-card-title")

      [card_slot] = card["slots"]
      assert card_slot["name"] == "inner_block"
      assert card_slot["opts"]["required"] == true

      [title_slot] = title["slots"]
      assert title_slot["opts"]["required"] == false
    end
  end

  ## ─── Idempotency ───────────────────────────────────────────────────

  describe "convert/5 — idempotency" do
    test "byte-identical output for identical input",
         %{button_exs: e, button_eex: t} do
      {:ok, a} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      {:ok, b} = CmsBundleExporter.convert(e, t, "kit", "1.0")
      assert a == b
    end
  end

  ## ─── Live components ───────────────────────────────────────────────

  describe "convert/5 — a live component" do
    test "the row says it is stateful", %{live_exs: e, live_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert [component] = cps
      assert component["stateful"] == true
    end

    # `render/1` is the ~H-bearing function on EVERY live component, so naming the row after it
    # would ship a kit of them as one `kit-render` repeatedly upserted over itself.
    test "is named after the .exs, not after render/1", %{live_exs: e, live_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert by_name(cps, "kit-sample-live-counter")
      refute by_name(cps, "kit-render")
    end

    # The consuming CMS emits `use <Web>, :live_component` itself. This line spliced into the
    # prelude would land in a module that already said that.
    test "`use Phoenix.LiveComponent` never reaches the prelude", %{live_exs: e, live_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert [component] = cps
      refute to_string(component["extra"]["prelude"]) =~ "Phoenix.LiveComponent"
    end

    test "its callbacks ride helpers, where the CMS looks for them", %{live_exs: e, live_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert [component] = cps
      names = Enum.map(component["helpers"], & &1["name"])

      assert "mount" in names
      assert "handle_event" in names
      assert "counter_class" in names
    end

    test "the template and its declared attrs survive", %{live_exs: e, live_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert [component] = cps
      assert component["template"] =~ "phx-target={@myself}"
      assert Enum.find(component["attrs"], &(&1["name"] == "step"))["opts"]["default"] == 1
    end

    test "a function component is not stateful by omission", %{button_exs: e, button_eex: t} do
      {:ok, %{components: cps}} = CmsBundleExporter.convert(e, t, "kit", "1.0")

      assert Enum.all?(cps, &(&1["stateful"] == false))
    end
  end

  describe "convert/5 — shapes a live component cannot have" do
    test "two public components in one file" do
      eex = """
      defmodule <%= @module %> do
        use Phoenix.LiveComponent

        def render(assigns), do: ~H"<div>one</div>"
        def other(assigns), do: ~H"<div>two</div>"
      end
      """

      assert {:error, {:live_component_with_many_components, "sample_bad", names}} =
               CmsBundleExporter.convert(live_exs(), eex, "kit", "1.0")

      assert "render" in names and "other" in names
    end

    test "a dispatching def with several clauses" do
      eex = """
      defmodule <%= @module %> do
        use Phoenix.LiveComponent

        def render(%{size: "small"} = assigns), do: ~H"<div>small</div>"
        def render(assigns), do: ~H"<div>big</div>"
      end
      """

      assert {:error, {:live_component_dispatches_through_clauses, "sample_bad", "render"}} =
               CmsBundleExporter.convert(live_exs(), eex, "kit", "1.0")
    end

    test "an attr LiveView assigns itself" do
      eex = """
      defmodule <%= @module %> do
        use Phoenix.LiveComponent

        attr :uploads, :map, default: %{}
        def render(assigns), do: ~H"<div>up</div>"
      end
      """

      assert {:error, {:live_component_declares_reserved_attrs, "sample_bad", ["uploads"]}} =
               CmsBundleExporter.convert(live_exs(), eex, "kit", "1.0")
    end

    test "no component at all" do
      eex = """
      defmodule <%= @module %> do
        use Phoenix.LiveComponent

        def mount(socket), do: {:ok, socket}
      end
      """

      assert {:error, {:live_component_without_template, "sample_bad"}} =
               CmsBundleExporter.convert(live_exs(), eex, "kit", "1.0")
    end

    # The .exs is what the bundle carries, so a source that says live while its config stays silent
    # exports as an ordinary function component — with the state it was written for gone.
    test "a source that says live while its .exs does not is warned about, and still exports" do
      eex = """
      defmodule <%= @module %> do
        use Phoenix.LiveComponent

        def render(assigns), do: ~H"<div>quiet</div>"
      end
      """

      warning =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          assert {:ok, %{components: [component]}} =
                   CmsBundleExporter.convert(live_exs("doc_url: \"internal\""), eex, "kit", "1.0")

          send(self(), {:component, component})
        end)

      assert warning =~ "stateful: true"
      assert_received {:component, component}
      assert component["stateful"] == false
      assert component["name"] == "kit-sample-bad"
    end
  end

  ## ─── HEEx tag rewriter unit tests ──────────────────────────────────

  describe "HeexTagRewriter.rewrite/3" do
    test "no siblings → input unchanged" do
      input = ~s|<button><.icon name="x"/></button>|
      assert HeexTagRewriter.rewrite(input, MapSet.new(), "kit") == input
    end

    test "sibling self-closing tag rewritten" do
      input = ~s|<button><.foo size="md"/></button>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ ~s|<.component component_name="kit-foo"|
      assert out =~ ~s|size="md"|
      refute out =~ ~s|<.foo |
    end

    test "sibling open + close tags both rewritten" do
      input = ~s|<.foo>hello</.foo>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ ~s|<.component component_name="kit-foo"|
      assert out =~ "</.component>"
      refute out =~ "</.foo>"
    end

    test "non-sibling tags left alone" do
      input = ~s|<.foo/><.bar/>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ ~s|<.component component_name="kit-foo"|
      assert out =~ "<.bar/>"
    end

    test "underscore → hyphen in component_name attribute" do
      input = ~s|<.button_indicator/>|
      siblings = MapSet.new(["button_indicator"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ ~s|component_name="kit-button-indicator"|
    end

    test "tag name embedded in HTML attribute string is NOT rewritten" do
      input = ~s|<input value="<.foo/>"/>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      # The `<.foo/>` sits in the quoted `value="..."` of the enclosing `<input>`, which is HTML
      # text rather than HEEx, so the rewriter leaves the whole tag as it was.
      assert out == input
    end

    test "EEx interpolation `<%= @foo %>` is left untouched" do
      input = ~s|<%= @whatever %><.bar/>|
      siblings = MapSet.new(["bar"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ "<%= @whatever %>"
      assert out =~ ~s|component_name="kit-bar"|
    end

    test "HTML comments `<!-- ... -->` skipped" do
      input = ~s|<!-- <.foo/> --><.foo/>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      # Comment content unchanged; outer tag rewritten
      assert out =~ "<!-- <.foo/> -->"
      assert out =~ ~s|component_name="kit-foo"|
    end

    test "preserves attribute spread and event bindings" do
      input = ~s|<.foo phx-click="bump" {@rest}/>|
      siblings = MapSet.new(["foo"])
      out = HeexTagRewriter.rewrite(input, siblings, "kit")
      assert out =~ ~s|component_name="kit-foo"|
      assert out =~ ~s|phx-click="bump"|
      assert out =~ "{@rest}"
    end
  end
end
