defmodule Mix.Tasks.Mishka.Ui.UninstallTest do
  use ExUnit.Case
  import MishkaChelekom.ComponentTestHelper
  alias Mix.Tasks.Mishka.Ui.Uninstall
  @moduletag :igniter

  # Note: Igniter.Test.test_project uses app_name: :test by default,
  # so web module is "test_web" and components path is "lib/test_web/components/"
  #
  # The --all flag requires scanning the real filesystem which doesn't work
  # in Igniter's virtual test environment. Tests for --all use explicit component
  # names instead to demonstrate the same functionality.

  setup do
    Application.ensure_all_started(:owl)
    :ok
  end

  describe "argument validation" do
    test "requires component name or --all flag" do
      igniter =
        test_project_with_formatter()
        |> Igniter.compose_task(Uninstall, [])

      issues_text = Enum.join(igniter.issues, " ")
      assert String.contains?(issues_text, "Please specify components")
      assert String.contains?(issues_text, "--all")
    end

    test "accepts single component name" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/accordion.ex", """
        defmodule TestWeb.Components.Accordion do
          use Phoenix.Component
          def accordion(assigns), do: ~H"<div>Accordion</div>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["accordion", "--yes"])

      issues_text = Enum.join(igniter.issues, " ")
      refute String.contains?(issues_text, "Please specify components")
    end

    test "accepts comma-separated component names" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/accordion.ex", """
        defmodule TestWeb.Components.Accordion do
          use Phoenix.Component
          def accordion(assigns), do: ~H"<div>Accordion</div>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["accordion,button", "--yes"])

      issues_text = Enum.join(igniter.issues, " ")
      refute String.contains?(issues_text, "Please specify components")
    end
  end

  describe "npm packages (assets/package.json is the user's file)" do
    defp with_editor(files \\ %{}) do
      test_project_with_formatter(
        files:
          Map.merge(
            %{
              "lib/test_web/components/headless/editor.ex" =>
                "defmodule TestWeb.Components.Headless.Editor do\nend\n"
            },
            files
          )
      )
    end

    test "reports the orphaned packages instead of removing them by default" do
      igniter =
        with_editor()
        |> Igniter.compose_task(Uninstall, ["editor", "--headless", "--yes"])

      notices = Enum.join(igniter.notices, " ")

      assert notices =~ "@tiptap/core",
             "an uninstall must say which npm packages are now unused"

      assert notices =~ "--include-npm", "it must say how to actually remove them"

      refute Igniter.has_changes?(igniter, ["assets/package.json"]),
             "package.json must never be touched without --include-npm"
    end

    # `"@tiptap/core" => "3.32.3"`: ours, untouched since we wrote it -> removable.
    # `"@tiptap/starter-kit" => "9.9.9"`: the project pinned its own version -> must survive.
    test "--include-npm removes only packages still pinned at the version we declared" do
      manifest =
        Jason.encode!(
          %{
            "name" => "test",
            "dependencies" => %{
              "@tiptap/core" => "3.32.3",
              "@tiptap/pm" => "3.32.3",
              "@tiptap/starter-kit" => "9.9.9"
            }
          },
          pretty: true
        ) <> "\n"

      igniter =
        with_editor(%{"assets/package.json" => manifest})
        |> Igniter.compose_task(Uninstall, ["editor", "--headless", "--include-npm", "--yes"])

      deps =
        igniter.rewrite.sources["assets/package.json"]
        |> Rewrite.Source.get(:content)
        |> Jason.decode!()
        |> Map.get("dependencies")

      refute Map.has_key?(deps, "@tiptap/core")
      refute Map.has_key?(deps, "@tiptap/pm")

      assert deps["@tiptap/starter-kit"] == "9.9.9",
             "a version the project changed is theirs now — removing it would break their build"

      assert Enum.join(igniter.notices, " ") =~ "@tiptap/starter-kit"
    end
  end

  describe "component file removal" do
    test "removes component file when it exists" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("priv/components/button.exs", """
        [button: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      assert "lib/test_web/components/button.ex" in igniter.rms
    end

    test "removes multiple component files" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button,alert", "--yes"])

      assert "lib/test_web/components/button.ex" in igniter.rms
      assert "lib/test_web/components/alert.ex" in igniter.rms
    end

    test "a component that is not installed is reported, not counted as removed" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("assets/vendor/mishka_components.js", "export default {}\n")
        |> Igniter.compose_task(Uninstall, ["non_existent_component", "--yes"])

      notices_text = Enum.join(igniter.notices, " ")
      assert notices_text =~ "Nothing to uninstall"
      assert notices_text =~ "Not installed: non_existent_component"
      refute notices_text =~ "Components removed"
      refute notices_text =~ "All Mishka components removed"
      assert igniter.issues == []
      assert igniter.rms == [], "nothing was installed, so the shared JS must stay"
      assert Igniter.exists?(igniter, "assets/vendor/mishka_components.js")
    end

    test "removes what is installed and names what is not" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button,non_existent_component", "--yes"])

      notices_text = Enum.join(igniter.notices, " ")
      assert igniter.rms == ["lib/test_web/components/button.ex"]
      assert notices_text =~ "Components removed: 1"
      assert notices_text =~ "Not installed: non_existent_component"
    end
  end

  describe "module prefix support" do
    test "finds components with module prefix" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("priv/mishka_chelekom/config.exs", """
        import Config
        config :mishka_chelekom, module_prefix: "mishka_"
        """)
        |> Igniter.create_new_file("lib/test_web/components/mishka_accordion.ex", """
        defmodule TestWeb.Components.MishkaAccordion do
          use Phoenix.Component
          def accordion(assigns), do: ~H"<div>Accordion</div>"
        end
        """)
        |> Igniter.create_new_file("priv/components/accordion.exs", """
        [accordion: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["accordion", "--yes"])

      assert "lib/test_web/components/mishka_accordion.ex" in igniter.rms
    end
  end

  describe "JavaScript hook management" do
    test "removes JS file when no other component uses it" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/clipboard.ex", """
        defmodule TestWeb.Components.Clipboard do
          use Phoenix.Component
          def clipboard(assigns), do: ~H"<div>Clipboard</div>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/clipboard.js", """
        export default { mounted() {} };
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/clipboard.exs", """
        [clipboard: [
          args: [],
          necessary: [],
          optional: [],
          scripts: [%{type: "file", file: "clipboard.js", module: "Clipboard", imports: "import Clipboard from \\"./clipboard.js\\";"}]
        ]]
        """)
        |> Igniter.compose_task(Uninstall, ["clipboard", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/clipboard.ex" in igniter.rms
      # JS file should also be removed when no other component uses it
      assert "assets/vendor/clipboard.js" in igniter.rms
    end

    test "preserves JS file when other component uses it" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/accordion.ex", """
        defmodule TestWeb.Components.Accordion do
          use Phoenix.Component
          def accordion(assigns), do: ~H"<div>Accordion</div>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/collapse.ex", """
        defmodule TestWeb.Components.Collapse do
          use Phoenix.Component
          def collapse(assigns), do: ~H"<div>Collapse</div>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/collapsible.js", """
        export default { mounted() {} };
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/accordion.exs", """
        [accordion: [
          args: [],
          necessary: [],
          optional: [],
          scripts: [%{type: "file", file: "collapsible.js", module: "Collapsible", imports: "import Collapsible from \\"./collapsible.js\\";"}]
        ]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/collapse.exs", """
        [collapse: [
          args: [],
          necessary: [],
          optional: [],
          scripts: [%{type: "file", file: "collapsible.js", module: "Collapsible", imports: "import Collapsible from \\"./collapsible.js\\";"}]
        ]]
        """)
        |> Igniter.compose_task(Uninstall, ["accordion", "--yes"])

      # Should NOT remove collapsible.js since collapse still uses it
      refute "assets/vendor/collapsible.js" in igniter.rms
      # Should remove the accordion component
      assert "lib/test_web/components/accordion.ex" in igniter.rms
    end

    test "keeps JS files with --keep-js flag" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/clipboard.ex", """
        defmodule TestWeb.Components.Clipboard do
          use Phoenix.Component
          def clipboard(assigns), do: ~H"<div>Clipboard</div>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/clipboard.js", """
        export default { mounted() {} };
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/clipboard.exs", """
        [clipboard: [
          args: [],
          necessary: [],
          optional: [],
          scripts: [%{type: "file", file: "clipboard.js", module: "Clipboard", imports: "import Clipboard from \\"./clipboard.js\\";"}]
        ]]
        """)
        |> Igniter.compose_task(Uninstall, ["clipboard", "--yes", "--keep-js"])

      # Should NOT remove the JS file with --keep-js
      refute "assets/vendor/clipboard.js" in igniter.rms
      # But should still remove the component
      assert "lib/test_web/components/clipboard.ex" in igniter.rms
    end
  end

  describe "--dry-run flag" do
    test "does not modify files in dry-run mode" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--dry-run"])

      # In dry-run mode, nothing should be removed
      assert igniter.rms == []

      notices_text = Enum.join(igniter.notices, " ")
      assert String.contains?(notices_text, "Dry-run complete")
    end
  end

  describe "option aliases" do
    test "supports -d for --dry-run" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "-d"])

      notices_text = Enum.join(igniter.notices, " ")
      assert String.contains?(notices_text, "Dry-run complete")
    end

    test "supports -y for --yes" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "-y"])

      assert "lib/test_web/components/button.ex" in igniter.rms
    end

    test "supports -a for --all with explicit components" do
      # Note: -a/--all requires real filesystem, so we test with explicit component names
      # to verify the alias is recognized
      igniter =
        test_project_with_formatter()
        |> Igniter.compose_task(Uninstall, ["-a"])

      # Should not have "Please specify components" error since -a is provided
      issues_text = Enum.join(igniter.issues, " ")
      refute String.contains?(issues_text, "Please specify components")
    end

    test "supports -V for --verbose" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "-y", "-V"])

      # Verbose should still complete successfully
      assert "lib/test_web/components/button.ex" in igniter.rms
    end
  end

  describe "cleanup when all components removed" do
    test "removes mishka_components.js when last component is removed" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/mishka_components.js", """
        const Components = {};
        export default Components;
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # mishka_components.js should be removed when no components remain
      assert "assets/vendor/mishka_components.js" in igniter.rms
    end

    test "keeps mishka_components.js with --keep-js" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/mishka_components.js", """
        const Components = {};
        export default Components;
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes", "--keep-js"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # mishka_components.js should NOT be removed with --keep-js
      refute "assets/vendor/mishka_components.js" in igniter.rms
    end
  end

  describe "notices" do
    test "shows completion notice after uninstall" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      notices_text = Enum.join(igniter.notices, " ")
      assert String.contains?(notices_text, "Uninstall complete")
      assert String.contains?(notices_text, "Components removed")
    end
  end

  # `assets/css/app.css` as `mix phx.new` 1.8 writes it.
  @phoenix_app_css File.read!(Path.expand("../../fixtures/css/phoenix_app.css", __DIR__))

  defp with_styled_button(app_css) do
    test_project_with_formatter(
      files: %{
        "lib/test_web/components/button.ex" => """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """,
        "assets/vendor/mishka_chelekom.css" => "",
        "assets/css/app.css" => app_css
      }
    )
  end

  defp uninstall_all(igniter),
    do: Igniter.compose_task(igniter, Uninstall, ["button", "--yes", "--all"])

  defp app_css(igniter) do
    {_, source} = Rewrite.source(igniter.rewrite, "assets/css/app.css")
    Rewrite.Source.get(source, :content)
  end

  describe "--include-css option" do
    test "removes CSS file when --all and --include-css are used" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("assets/vendor/mishka_chelekom.css", """
        /* Mishka Chelekom styles */
        .button { display: inline-block; }
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes", "--all", "--include-css"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # CSS should be removed with --include-css
      assert "assets/vendor/mishka_chelekom.css" in igniter.rms
    end

    test "keeps CSS file without --include-css" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("assets/vendor/mishka_chelekom.css", """
        /* Mishka Chelekom styles */
        .button { display: inline-block; }
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # CSS should NOT be removed without --include-css
      refute "assets/vendor/mishka_chelekom.css" in igniter.rms
    end

    test "removes the @import and Chelekom's tokens, and keeps the project's own @theme" do
      igniter =
        with_styled_button("""
        @import "tailwindcss";
        @import "../vendor/mishka_chelekom.css";

        @theme {
          --color-primary: blue;
          --color-secondary: green;
          --color-primary-light: var(--primary-light);
        }

        .my-custom-class {
          color: red;
        }
        """)
        |> uninstall_all()

      assert "assets/vendor/mishka_chelekom.css" in igniter.rms

      assert app_css(igniter) == """
             @import "tailwindcss";

             @theme {
               --color-primary: blue;
               --color-secondary: green;
             }

             .my-custom-class {
               color: red;
             }
             """
    end

    test "a generation and then an uninstall give the stock Phoenix app.css back" do
      igniter =
        @phoenix_app_css
        |> with_styled_button()
        |> MishkaChelekom.Generators.Assets.setup_styled_css([])

      assert app_css(igniter) =~ "--color-primary-light: var(--primary-light);"
      assert app_css(uninstall_all(igniter)) == @phoenix_app_css
    end

    test "a generation and then an uninstall leave the project's @theme as it was" do
      original = """
      @import "tailwindcss";

      @theme {
        /* Custom font family */
        --font-caveat: "caveat", cursive;

        /* Brand */
        --color-brand: #1eb0ff;
      }
      """

      igniter =
        original
        |> with_styled_button()
        |> MishkaChelekom.Generators.Assets.setup_styled_css([])

      assert app_css(igniter) =~ "--color-base-border-light"
      assert app_css(uninstall_all(igniter)) == original
    end

    test "@theme inline is the project's, and stays" do
      igniter =
        with_styled_button("""
        @import "tailwindcss";
        @import "../vendor/mishka_chelekom.css";

        @theme inline {
          --color-primary-light: var(--primary-light);
        }
        """)
        |> uninstall_all()

      assert app_css(igniter) == """
             @import "tailwindcss";

             @theme inline {
               --color-primary-light: var(--primary-light);
             }
             """
    end

    test "a Chelekom token the project changed is the project's now, and stays" do
      igniter =
        with_styled_button("""
        @import "tailwindcss";
        @import "../vendor/mishka_chelekom.css";

        @theme {
          --color-primary-light: #0ea5e9;
          --color-danger-light: var(--danger-light);
        }
        """)
        |> uninstall_all()

      assert app_css(igniter) == """
             @import "tailwindcss";

             @theme {
               --color-primary-light: #0ea5e9;
             }
             """
    end

    test "an app.css with nothing of Chelekom's in it is left byte for byte" do
      css = "@import \"tailwindcss\";\r\n\r\n.a {\r\n  color: red;\r\n}\r\n\r\n\r\n"
      igniter = css |> with_styled_button() |> uninstall_all()

      assert "assets/vendor/mishka_chelekom.css" in igniter.rms
      assert app_css(igniter) == css
    end

    test "an app.css igniter_css cannot read stops the uninstall and names the file" do
      assert_raise RuntimeError, ~r/failed on assets\/css\/app.css/, fn ->
        ".a { color: red;\n" |> with_styled_button() |> uninstall_all()
      end
    end

    test "a headless uninstall takes only its own import, and leaves the theme" do
      css = """
      @import "tailwindcss";
      @import "../vendor/mishka_chelekom.css";
      @import "../vendor/mishka_chelekom_headless.css";

      @theme {
        --color-primary-light: var(--primary-light);
      }
      """

      igniter =
        test_project_with_formatter(
          files: %{
            "lib/test_web/components/headless/editor.ex" =>
              "defmodule TestWeb.Components.Headless.Editor do\nend\n",
            "assets/vendor/mishka_chelekom_headless.css" => "",
            "assets/css/app.css" => css
          }
        )
        |> Igniter.compose_task(Uninstall, ["editor", "--headless", "--yes", "--all"])

      assert "assets/vendor/mishka_chelekom_headless.css" in igniter.rms

      assert app_css(igniter) ==
               String.replace(css, ~s|@import "../vendor/mishka_chelekom_headless.css";\n|, "")
    end
  end

  describe "--include-config option" do
    test "removes config file when --all and --include-config are used" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("priv/mishka_chelekom/config.exs", """
        import Config
        config :mishka_chelekom, []
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes", "--all", "--include-config"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # Config should be removed with --all and --include-config
      assert "priv/mishka_chelekom/config.exs" in igniter.rms
    end

    test "keeps config file without --include-config" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("priv/mishka_chelekom/config.exs", """
        import Config
        config :mishka_chelekom, []
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      # Config should NOT be removed without --include-config
      refute "priv/mishka_chelekom/config.exs" in igniter.rms
    end
  end

  describe "dependency warnings" do
    test "blocks removal with --yes when dependencies exist (requires --force)" do
      # When using --yes without --force, removal is blocked if dependencies exist
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/modal.ex", """
        defmodule TestWeb.Components.Modal do
          use Phoenix.Component
          def modal(assigns), do: ~H"<div>Modal</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/modal.exs", """
        [modal: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["icon", "--yes"])

      # Should be blocked - icon not removed because modal depends on it
      assert igniter.issues != []
      assert Enum.any?(igniter.issues, &String.contains?(&1, "Cannot remove components"))
    end

    test "completes removal with --force even when dependencies exist" do
      # When using --force, removal proceeds with warnings
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/modal.ex", """
        defmodule TestWeb.Components.Modal do
          use Phoenix.Component
          def modal(assigns), do: ~H"<div>Modal</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/modal.exs", """
        [modal: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["icon", "--yes", "--force"])

      # Icon should be removed with --force
      assert "lib/test_web/components/icon.ex" in igniter.rms
      # Modal should NOT be removed
      refute "lib/test_web/components/modal.ex" in igniter.rms
    end

    test "detects multiple components depending on the same component" do
      # When icon is removed, button, modal, and alert all depend on it
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/modal.ex", """
        defmodule TestWeb.Components.Modal do
          use Phoenix.Component
          def modal(assigns), do: ~H"<div>Modal</div>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/modal.exs", """
        [modal: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/alert.exs", """
        [alert: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["icon", "--yes"])

      # Should be blocked - multiple components depend on icon
      assert igniter.issues != []
      assert Enum.any?(igniter.issues, &String.contains?(&1, "Cannot remove components"))
      # The error should mention button, modal, and alert
      error_msg = Enum.join(igniter.issues, " ")

      assert String.contains?(error_msg, "button")
      assert String.contains?(error_msg, "modal")
      assert String.contains?(error_msg, "alert")
    end

    test "cascade removes dependent components when specified" do
      # Removing icon,button,modal,alert together should work
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/modal.ex", """
        defmodule TestWeb.Components.Modal do
          use Phoenix.Component
          def modal(assigns), do: ~H"<div>Modal</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/modal.exs", """
        [modal: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        # Remove all together - no dependency issues
        |> Igniter.compose_task(Uninstall, ["icon,button,modal", "--yes"])

      # All should be removed
      assert "lib/test_web/components/icon.ex" in igniter.rms
      assert "lib/test_web/components/button.ex" in igniter.rms
      assert "lib/test_web/components/modal.ex" in igniter.rms
    end

    test "detects nested dependencies (card -> alert -> icon)" do
      # card depends on alert, alert depends on icon
      # Removing icon should warn about alert (direct) and card will be warned when alert is cascade-removed
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/card.ex", """
        defmodule TestWeb.Components.Card do
          use Phoenix.Component
          def card(assigns), do: ~H"<div>Card</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/alert.exs", """
        [alert: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/card.exs", """
        [card: [args: [], necessary: ["alert"], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["icon", "--yes"])

      # Should be blocked - alert depends on icon
      assert igniter.issues != []
      error_msg = Enum.join(igniter.issues, " ")
      assert String.contains?(error_msg, "alert")
    end

    test "removes entire dependency chain when all specified" do
      # card -> alert -> icon, removing all should work
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/card.ex", """
        defmodule TestWeb.Components.Card do
          use Phoenix.Component
          def card(assigns), do: ~H"<div>Card</div>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/alert.exs", """
        [alert: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/card.exs", """
        [card: [args: [], necessary: ["alert"], optional: [], scripts: []]]
        """)
        |> Igniter.compose_task(Uninstall, ["icon,alert,card", "--yes"])

      # All should be removed
      assert "lib/test_web/components/icon.ex" in igniter.rms
      assert "lib/test_web/components/alert.ex" in igniter.rms
      assert "lib/test_web/components/card.ex" in igniter.rms
    end
  end

  describe "apply_cascade_choice/3" do
    test "continue choice returns igniter unchanged" do
      igniter =
        test_project_with_formatter()
        |> Igniter.assign(:opts, %{
          verbose: false,
          dry_run: false,
          yes: true,
          force: false,
          all: false,
          keep_js: false,
          include_css: false,
          include_config: false
        })
        |> Igniter.assign(:user_config, [])
        |> Igniter.assign(:components, ["icon"])

      result = Uninstall.apply_cascade_choice(igniter, :continue, ["button"])

      assert result == igniter
    end

    test "cancel choice adds issue to igniter" do
      igniter =
        test_project_with_formatter()
        |> Igniter.assign(:opts, %{
          verbose: false,
          dry_run: false,
          yes: true,
          force: false,
          all: false,
          keep_js: false,
          include_css: false,
          include_config: false
        })
        |> Igniter.assign(:user_config, [])
        |> Igniter.assign(:components, ["icon"])

      result = Uninstall.apply_cascade_choice(igniter, :cancel, ["button"])

      assert result.issues != []
      assert Enum.any?(result.issues, &String.contains?(&1, "cancelled"))
    end

    test "cascade choice adds dependent components to removal list" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/icon.ex", """
        defmodule TestWeb.Components.Icon do
          use Phoenix.Component
          def icon(assigns), do: ~H"<svg>Icon</svg>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/icon.exs", """
        [icon: [args: [], necessary: [], optional: [], scripts: []]]
        """)
        |> Igniter.create_new_file("deps/mishka_chelekom/priv/components/button.exs", """
        [button: [args: [], necessary: ["icon"], optional: [], scripts: []]]
        """)
        |> Igniter.assign(:opts, %{
          verbose: false,
          dry_run: false,
          yes: true,
          force: false,
          all: false,
          headless: false,
          keep_js: false,
          include_css: false,
          include_config: false
        })
        |> Igniter.assign(:user_config, [])
        |> Igniter.assign(:components, [{"icon", :styled}])

      # icon alone cannot go: button depends on it
      blocked = Uninstall.apply_cascade_choice(igniter, :cascade, [])
      assert Enum.any?(blocked.issues, &String.contains?(&1, "Cannot remove components"))

      # with button in the removal list too, nothing that stays depends on what goes
      result = Uninstall.apply_cascade_choice(igniter, :cascade, [{"button", :styled}])
      assert result.issues == []
    end
  end

  describe "import macro cleanup" do
    @macro_path "lib/test_web/components/mishka_components.ex"

    defp with_button_and_alert(igniter) do
      igniter
      |> Igniter.create_new_file("lib/test_web/components/button.ex", """
      defmodule TestWeb.Components.Button do
        use Phoenix.Component
        def button(assigns), do: ~H"<button>Button</button>"
      end
      """)
      |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
      defmodule TestWeb.Components.Alert do
        use Phoenix.Component
        def alert(assigns), do: ~H"<div>Alert</div>"
      end
      """)
    end

    defp macro_content(igniter) do
      {_, source} = Rewrite.source(igniter.rewrite, @macro_path)
      Rewrite.Source.get(source, :content)
    end

    test "removes the component's entry from imports/0" do
      igniter =
        test_project_with_formatter()
        |> with_button_and_alert()
        |> Igniter.create_new_file(@macro_path, """
        defmodule TestWeb.Components.MishkaComponents do
          @moduledoc false

          defmacro __using__(_) do
            for {module, opts} <- imports() do
              quote do: import(unquote(module), unquote(opts))
            end
          end

          defp imports do
            [
              {TestWeb.Components.Alert, only: [alert: 1]},
              {TestWeb.Components.Button, only: [button: 1]}
            ]
          end
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      content = macro_content(igniter)
      refute content =~ "TestWeb.Components.Button"
      assert content =~ "{TestWeb.Components.Alert, only: [alert: 1]}"
    end

    @headless_macro_path "lib/test_web/components/mishka_headless_components.ex"

    defp headless_macro(igniter, entries) do
      igniter
      |> Igniter.create_new_file("lib/test_web/components/headless/accordion.ex", """
      defmodule TestWeb.Components.Headless.Accordion do
        use Phoenix.Component
        def accordion(assigns), do: ~H"<div>Accordion</div>"
      end
      """)
      |> Igniter.create_new_file("lib/test_web/components/headless/dialog.ex", """
      defmodule TestWeb.Components.Headless.Dialog do
        use Phoenix.Component
        def dialog(assigns), do: ~H"<div>Dialog</div>"
      end
      """)
      |> Igniter.create_new_file(@headless_macro_path, """
      defmodule TestWeb.Components.MishkaHeadlessComponents do
        @moduledoc false

        defmacro __using__(_) do
          for {module, opts} <- imports() do
            quote do: import(unquote(module), unquote(opts))
          end
        end

        defp imports do
          [
            #{entries}
          ]
        end
      end
      """)
    end

    test "a headless uninstall edits only the headless macro" do
      igniter =
        test_project_with_formatter()
        |> with_button_and_alert()
        |> headless_macro("""
        {TestWeb.Components.Headless.Accordion, only: [accordion: 1]},
        {TestWeb.Components.Headless.Dialog, only: [dialog: 1]}
        """)
        |> Igniter.create_new_file(@macro_path, """
        defmodule TestWeb.Components.MishkaComponents do
          defp imports do
            [{TestWeb.Components.Button, only: [button: 1]}]
          end
        end
        """)
        |> Igniter.compose_task(Uninstall, ["accordion", "--headless", "--yes"])

      {_, source} = Rewrite.source(igniter.rewrite, @headless_macro_path)
      content = Rewrite.Source.get(source, :content)
      refute content =~ "Headless.Accordion"
      assert content =~ "Headless.Dialog"
      assert macro_content(igniter) =~ "TestWeb.Components.Button"
    end

    test "removing the last styled component drops the styled use while headless stays" do
      web_ex = """
      defmodule TestWeb do
        defp html_helpers do
          quote do
            use Phoenix.Component
            use TestWeb.Components.MishkaComponents
            use TestWeb.Components.MishkaHeadlessComponents
          end
        end
      end
      """

      igniter =
        test_project_with_formatter(files: %{"lib/test_web.ex" => web_ex})
        |> with_button_and_alert()
        |> Igniter.rm("lib/test_web/components/alert.ex")
        |> headless_macro("{TestWeb.Components.Headless.Accordion, only: [accordion: 1]}")
        |> Igniter.create_new_file(@macro_path, """
        defmodule TestWeb.Components.MishkaComponents do
          defp imports do
            [{TestWeb.Components.Button, only: [button: 1]}]
          end
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      web = Rewrite.Source.get(source, :content)
      refute web =~ "use TestWeb.Components.MishkaComponents"
      assert web =~ "use TestWeb.Components.MishkaHeadlessComponents"
      assert Rewrite.has_source?(igniter.rewrite, @headless_macro_path)
    end

    test "removing the last headless component deletes the headless macro, not the styled one" do
      igniter =
        test_project_with_formatter(
          files: %{
            "lib/test_web.ex" => """
            defmodule TestWeb do
              defp html_helpers do
                quote do
                  use Phoenix.Component
                  use TestWeb.Components.MishkaHeadlessComponents
                end
              end
            end
            """
          }
        )
        |> with_button_and_alert()
        |> headless_macro("{TestWeb.Components.Headless.Accordion, only: [accordion: 1]}")
        |> Igniter.rm("lib/test_web/components/headless/dialog.ex")
        |> Igniter.create_new_file(@macro_path, """
        defmodule TestWeb.Components.MishkaComponents do
          defp imports do
            [{TestWeb.Components.Button, only: [button: 1]}]
          end
        end
        """)
        |> Igniter.compose_task(Uninstall, ["accordion", "--headless", "--yes"])

      assert igniter.rewrite.sources[@macro_path]

      refute Rewrite.has_source?(igniter.rewrite, @headless_macro_path)
      assert Rewrite.has_source?(igniter.rewrite, @macro_path)

      {_, web} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      refute Rewrite.Source.get(web, :content) =~ "MishkaHeadlessComponents"
    end

    test "removes the component's import from a macro written by an older generator" do
      igniter =
        test_project_with_formatter()
        |> with_button_and_alert()
        |> Igniter.create_new_file(@macro_path, """
        defmodule TestWeb.Components.MishkaComponents do
          defmacro __using__(_) do
            quote do
              import TestWeb.Components.Alert, only: [alert: 1]
              import TestWeb.Components.Button, only: [button: 1]
            end
          end
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      content = macro_content(igniter)
      refute content =~ "TestWeb.Components.Button"
      assert content =~ "import TestWeb.Components.Alert, only: [alert: 1]"
    end
  end

  describe "global import cleanup" do
    test "removes use MishkaComponents from html_helpers when all components removed" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web.ex", """
        defmodule TestWeb do
          defp html_helpers do
            quote do
              import Phoenix.HTML
              use TestWeb.Components.MishkaComponents
            end
          end
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms

      # use MishkaComponents should be removed from html_helpers
      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      content = Rewrite.Source.get(source, :content)

      refute content =~ "use TestWeb.Components.MishkaComponents"
      assert content =~ "import Phoenix.HTML"
    end

    test "keeps use MishkaComponents when other components remain" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web.ex", """
        defmodule TestWeb do
          defp html_helpers do
            quote do
              import Phoenix.HTML
              use TestWeb.Components.MishkaComponents
            end
          end
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Only button should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms
      refute "lib/test_web/components/alert.ex" in igniter.rms

      # use MishkaComponents should remain because alert still exists
      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      content = Rewrite.Source.get(source, :content)

      assert content =~ "use TestWeb.Components.MishkaComponents"
    end

    test "restores import CoreComponents when use MishkaComponents is removed" do
      # This simulates what happens when --global was used during installation
      # CoreComponents import was replaced with use MishkaComponents
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web.ex", """
        defmodule TestWeb do
          defp html_helpers do
            quote do
              import Phoenix.HTML
              use TestWeb.Components.MishkaComponents
            end
          end
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms

      # use MishkaComponents should be replaced with import CoreComponents
      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      content = Rewrite.Source.get(source, :content)

      refute content =~ "use TestWeb.Components.MishkaComponents"
      assert content =~ "import TestWeb.CoreComponents"
      assert content =~ "import Phoenix.HTML"
    end

    test "does not duplicate CoreComponents import if already present" do
      # This scenario: both CoreComponents import and MishkaComponents use exist
      # Should only remove MishkaComponents, not add duplicate CoreComponents
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web.ex", """
        defmodule TestWeb do
          defp html_helpers do
            quote do
              import Phoenix.HTML
              import TestWeb.CoreComponents
              use TestWeb.Components.MishkaComponents
            end
          end
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms

      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      content = Rewrite.Source.get(source, :content)

      # MishkaComponents should be removed
      refute content =~ "use TestWeb.Components.MishkaComponents"
      # CoreComponents should exist only once (not duplicated)
      assert content =~ "import TestWeb.CoreComponents"
      # Count occurrences of CoreComponents - should be exactly 1
      matches = Regex.scan(~r/import TestWeb\.CoreComponents/, content)
      assert Enum.count_until(matches, 2) == 1
    end

    test "restores CoreComponents import with proper positioning after other imports" do
      # When CoreComponents is restored, it should be placed logically with other imports
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web.ex", """
        defmodule TestWeb do
          defp html_helpers do
            quote do
              import Phoenix.HTML
              import Phoenix.LiveView.Helpers
              use TestWeb.Components.MishkaComponents
              alias TestWeb.Router.Helpers, as: Routes
            end
          end
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      {_, source} = Rewrite.source(igniter.rewrite, "lib/test_web.ex")
      content = Rewrite.Source.get(source, :content)

      # MishkaComponents should be removed and replaced with CoreComponents
      refute content =~ "use TestWeb.Components.MishkaComponents"
      assert content =~ "import TestWeb.CoreComponents"
      # Other imports and aliases should remain
      assert content =~ "import Phoenix.HTML"
      assert content =~ "import Phoenix.LiveView.Helpers"
      assert content =~ "alias TestWeb.Router.Helpers"
    end
  end

  describe "app.js cleanup" do
    test "removes MishkaComponents import and hook from app.js when all components removed" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("assets/js/app.js", """
        import { Socket } from "phoenix";
        import { LiveSocket } from "phoenix_live_view";
        import MishkaComponents from "../vendor/mishka_components.js";

        let liveSocket = new LiveSocket("/live", Socket, {
          hooks: { ...MishkaComponents }
        });
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Component should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms

      # app.js should have MishkaComponents import and hook removed
      {_, source} = Rewrite.source(igniter.rewrite, "assets/js/app.js")
      content = Rewrite.Source.get(source, :content)

      refute content =~ "import MishkaComponents"
      refute content =~ "...MishkaComponents"
      # Other imports should remain
      assert content =~ "import { Socket }"
      assert content =~ "import { LiveSocket }"
    end

    test "keeps app.js unchanged when other components remain" do
      igniter =
        test_project_with_formatter()
        |> Igniter.create_new_file("lib/test_web/components/button.ex", """
        defmodule TestWeb.Components.Button do
          use Phoenix.Component
          def button(assigns), do: ~H"<button>Button</button>"
        end
        """)
        |> Igniter.create_new_file("lib/test_web/components/alert.ex", """
        defmodule TestWeb.Components.Alert do
          use Phoenix.Component
          def alert(assigns), do: ~H"<div>Alert</div>"
        end
        """)
        |> Igniter.create_new_file("assets/js/app.js", """
        import { Socket } from "phoenix";
        import MishkaComponents from "../vendor/mishka_components.js";

        let liveSocket = new LiveSocket("/live", Socket, {
          hooks: { ...MishkaComponents }
        });
        """)
        |> Igniter.compose_task(Uninstall, ["button", "--yes"])

      # Only button should be removed
      assert "lib/test_web/components/button.ex" in igniter.rms

      # app.js should remain unchanged because alert still exists
      {_, source} = Rewrite.source(igniter.rewrite, "assets/js/app.js")
      content = Rewrite.Source.get(source, :content)

      assert content =~ "import MishkaComponents"
      assert content =~ "...MishkaComponents"
    end
  end
end
