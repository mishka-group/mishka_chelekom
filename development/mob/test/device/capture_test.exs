defmodule MishkaMob.Device.CaptureTest do
  @moduledoc """
  Screenshot capture for the component videos, not a behaviour test.

  Gated on `MOB_CAPTURE_DIR`: without it every test here passes at once, so the
  release device suite is unchanged. With it (the Mob Capture workflow), each
  test remounts one showcase page, drives it with real touches through the
  states its video needs, and saves a PNG per state under
  `$MOB_CAPTURE_DIR/<component>/`. `MOB_CAPTURE_SHARD=i/n` takes one share of
  the list. A step that fails is logged to `failures.log` and the capture
  goes on; the states before it are still real.

  The fourteen components with no page of their own are captured inside the
  host page that renders them (anchor in Nav Link, burger in Toolbar, ...).
  """
  use MishkaMob.DeviceCase, page: nil

  # {name, page slug, [{step, args}]} — steps are MishkaMob.Device helpers.
  @components [
    {"menu", :menu,
     [
       {:tap, ["menu-trigger"]},
       {:tap, ["row-grid-checked"]},
       {:tap, ["row-date-unchecked"]},
       {:tap, ["row-share-closed"]},
       {:scroll_into_view, ["row-email"]},
       {:tap, ["row-copy"]}
     ]},
    {"meter", :meter,
     [
       {:scroll_into_view, ["mt-up"]},
       {:tap, ["mt-up"]},
       {:tap, ["mt-up"]},
       {:tap, ["mt-down"]},
       {:tap, ["mt-down"]},
       {:tap, ["mt-down"]}
     ]},
    {"nav_link", :nav_link,
     [
       {:tap, ["nav-docs"]},
       {:tap, ["nav-settings"]},
       {:tap, ["nav-mail"]},
       {:tap, ["nav-inbox"]},
       {:tap, ["nav-reports"]},
       {:scroll_into_view, ["nav-team"]}
     ]},
    {"notification_preview", :notification_preview,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 250}, {200, 650}]}
     ]},
    {"number_field", :number_field,
     [
       {:tap, ["nf-qty-up"]},
       {:tap, ["nf-qty-up"]},
       {:tap, ["nf-qty-down"]},
       {:tap, ["nf-rate-up"]},
       {:tap, ["nf-price-up"]},
       {:scroll_into_view, ["nf-wide"]}
     ]},
    {"otp_field", :otp_field,
     [
       {:tap, ["otp-code"]},
       {:type, ["123"]},
       {:type, ["456"]},
       {:scroll_into_view, ["otp-masked"]},
       {:tap, ["otp-ref"]},
       {:type, ["Ab5563"]}
     ]},
    {"overflow_list", :overflow_list,
     [
       {:scroll_into_view, ["rail-handle"]},
       {:drag, ["rail-handle", {70, 0}]},
       {:drag, ["rail-handle", {-70, 0}]},
       {:scroll_into_view, ["langs"]},
       {:tap, ["more-counter"]},
       {:tap, ["more-counter"]}
     ]},
    {"page_header", :page_header,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 250}, {200, 650}]}
     ]},
    {"paragraph", :paragraph,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 250}, {200, 650}]}
     ]},
    {"pill", :pill,
     [
       {:scroll_into_view, ["tok-item_3"]},
       {:tap, ["tok-item_3-remove"]},
       {:tap, ["tok-item_0-remove"]},
       {:tap, ["pill-reset"]},
       {:tap, ["pick-elixir"]},
       {:tap, ["pick-swift"]}
     ]},
    {"popover", :popover,
     [
       {:tap, ["pop-trigger-closed"]},
       {:tap, ["pop-close"]},
       {:hold, ["hold-trigger-closed"]},
       {:tap, ["hold-trigger-open"]},
       {:tap, ["above-trigger-closed"]},
       {:scroll_into_view, ["chrome-panel"]}
     ]},
    {"preview_card", :preview_card,
     [
       {:tap, ["pc-elixir-trigger"]},
       {:hold, ["pc-elixir-trigger"]},
       {:tap, ["pc-elixir-follow-off"]},
       {:hold, ["pc-top-trigger"]},
       {:scroll_into_view, ["gallery"]},
       {:drag, ["gallery", {-160, 0}]}
     ]},
    {"progress", :progress,
     [
       {:scroll_into_view, ["pg-up"]},
       {:tap, ["pg-up"]},
       {:tap, ["pg-up"]},
       {:tap, ["pg-up"]},
       {:tap, ["pg-down"]},
       {:scroll_into_view, ["pg-connecting"]}
     ]},
    {"radio", :radio,
     [
       {:scroll_into_view, ["rd-pro-selected"]},
       {:tap, ["rd-team-empty"]},
       {:tap, ["rd-free-empty"]},
       {:tap, ["rd-pro-empty"]},
       {:scroll_into_view, ["rd-locked-on-selected"]},
       {:scroll_into_view, ["rd-large-selected"]}
     ]},
    {"radio_group", :radio_group,
     [
       {:scroll_into_view, ["rg-plan-pro-selected"]},
       {:tap, ["rg-plan-team-empty"]},
       {:tap, ["rg-size-l-empty"]},
       {:tap, ["rg-one-free-empty"]},
       {:scroll_into_view, ["rg-off-pro-empty"]},
       {:tap, ["rg-tier-starter-empty"]}
     ]},
    {"rating", :rating,
     [
       {:scroll_into_view, ["rating-45"]},
       {:scroll_into_view, ["rating-ten"]},
       {:scroll_into_view, ["rating-pick"]},
       {:touch, ["rating-pick", 0.9, 0.5]},
       {:touch, ["rating-pick", 0.5, 0.5]},
       {:touch, ["rating-pick", 0.2, 0.5]}
     ]},
    {"rolling_number", :rolling_number,
     [
       {:scroll_into_view, ["rn-count"]},
       {:tap, ["rn-roll"]},
       {:tap, ["rn-down"]},
       {:scroll_into_view, ["rn-count"]},
       {:tap, ["rn-reset"]},
       {:scroll_into_view, ["rn-comma"]}
     ]},
    {"scroll_area", :scroll_area,
     [
       {:swipe, [{200, 500}, {200, 300}]},
       {:swipe, [{200, 500}, {200, 300}]},
       {:swipe, [{320, 500}, {80, 500}]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"section_label", :section_label,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 250}, {200, 650}]}
     ]},
    {"segmented_control", :segmented_control,
     [
       {:scroll_into_view, ["sc-view-day-selected"]},
       {:tap, ["sc-view-week-idle"]},
       {:tap, ["sc-view-month-idle"]},
       {:tap, ["sc-theme-dark-idle"]},
       {:tap, ["sc-hug-l-idle"]},
       {:scroll_into_view, ["sc-off-mid-selected"]}
     ]},
    {"select", :select,
     [
       {:tap, ["sel-country-trigger-closed"]},
       {:tap, ["sel-country-option-iq-idle"]},
       {:tap, ["sel-lang-trigger-closed"]},
       {:tap, ["sel-lang-option-elixir-idle"]},
       {:tap, ["sel-lang-option-gleam-idle"]},
       {:tap, ["sel-lang-trigger-open"]},
       {:tap, ["sel-pizza-trigger-closed"]},
       {:tap, ["sel-pizza-option-onion-idle"]},
       {:tap, ["sel-pizza-option-cheese-idle"]},
       {:tap, ["sel-pizza-trigger-open"]}
     ]},
    {"semi_circle_progress", :semi_circle_progress,
     [
       {:scroll_into_view, ["sc-up"]},
       {:tap, ["sc-up"]},
       {:tap, ["sc-up"]},
       {:tap, ["sc-down"]},
       {:tap, ["sc-down"]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"separator", :separator,
     [
       {:scroll_into_view, ["sep-plain"]},
       {:scroll_into_view, ["sep-or"]},
       {:scroll_into_view, ["sep-year"]},
       {:scroll_into_view, ["sep-thick"]},
       {:scroll_into_view, ["sep-vert"]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"sheet", :sheet,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 500}, {200, 300}]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"skeleton", :skeleton,
     [
       {:scroll_into_view, ["sk-avatar"]},
       {:tap, ["sk-toggle"]},
       {:tap, ["sk-toggle"]},
       {:scroll_into_view, ["sk-text-2"]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"slider", :slider,
     [
       {:swipe_rel, [0.30, 0.42, 0.62, 0.42]},
       {:swipe_rel, [0.62, 0.42, 0.25, 0.42]},
       {:scroll_page, [{:page, 1}]},
       {:swipe_rel, [0.30, 0.45, 0.55, 0.45]},
       {:scroll_page, [{:page, 2}]}
     ]},
    {"splitter", :splitter,
     [
       {:scroll_into_view, ["panes-grip"]},
       {:drag, ["panes-grip", {-70, 0}]},
       {:drag, ["panes-grip", {90, 0}]},
       {:scroll_into_view, ["stack-grip"]},
       {:drag, ["stack-grip", {0, 50}]},
       {:scroll_into_view, ["bounded-grip"]}
     ]},
    {"spoiler", :spoiler,
     [
       {:scroll_into_view, ["sp-more-preview"]},
       {:tap, ["sp-more-control"]},
       {:tap, ["sp-more-control"]},
       {:tap, ["sp-custom-control"]},
       {:scroll_into_view, ["sp-bare-content"]},
       {:tap, ["sp-bare-control"]}
     ]},
    {"stat_bar", :stat_bar,
     [
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 650}, {200, 250}]},
       {:swipe, [{200, 250}, {200, 650}]}
     ]},
    {"switch", :switch,
     [
       {:scroll_into_view, ["sw-wifi"]},
       {:tap, ["sw-bluetooth"]},
       {:tap, ["sw-wifi"]},
       {:tap, ["sw-colored"]},
       {:scroll_into_view, ["sw-locked-on"]},
       {:tap, ["sw-airplane"]}
     ]},
    {"tabs", :tabs,
     [
       {:tap, ["main-tab-specs-idle"]},
       {:tap, ["main-tab-support-idle"]},
       {:scroll_into_view, ["many-strip"]},
       {:drag, ["many-strip", {-150, 0}]},
       {:tap, ["plain-tab-three-idle"]},
       {:scroll_into_view, ["locked-tab-locked-disabled"]}
     ]},
    {"tags_input", :tags_input,
     [
       {:scroll_into_view, ["ti-draft"]},
       {:focus, ["ti-draft"]},
       {:type, ["otp"]},
       {:type, ["\n"]},
       {:tap, ["ti-tag-elixir-remove"]},
       {:scroll_into_view, ["ti-bare-draft"]}
     ]},
    {"text_input", :text_input,
     [
       {:focus, ["ti-plain"]},
       {:type, ["Dune"]},
       {:scroll_into_view, ["ti-slots"]},
       {:focus, ["ti-slots"]},
       {:type, ["Arrival"]},
       {:swipe, [{200, 650}, {200, 250}]}
     ]},
    {"theme_icon", :theme_icon,
     [
       {:tap, ["ti-basic"]},
       {:tap, ["ti-basic"]},
       {:scroll_into_view, ["ti-var-gradient"]},
       {:hold, ["ti-meaning"]},
       {:hold, ["ti-meaning-alt"]},
       {:tap, ["ti-sw-light"]}
     ]},
    {"toast", :toast,
     [
       {:tap, ["tst-info"]},
       {:tap, ["tst-warning"]},
       {:tap, ["tst-success"]},
       {:tap, ["tst-1-close"]},
       {:tap, ["tst-top"]},
       {:tap, ["tst-toggle-markup"]}
     ]},
    {"toggle", :toggle,
     [
       {:scroll_into_view, ["tg-bold-pressed"]},
       {:tap, ["tg-italic-idle"]},
       {:tap, ["tg-under-idle"]},
       {:tap, ["tg-bold-pressed"]},
       {:scroll_into_view, ["tg-long-idle"]},
       {:scroll_into_view, ["tg-lockon-pressed"]}
     ]},
    {"toggle_group", :toggle_group,
     [
       {:scroll_into_view, ["tgg-align-center-pressed"]},
       {:tap, ["tgg-align-left-idle"]},
       {:tap, ["tgg-align-left-pressed"]},
       {:tap, ["tgg-style-under-idle"]},
       {:tap, ["tgg-view-cards-idle"]},
       {:scroll_into_view, ["tgg-off-on-pressed"]}
     ]},
    {"toolbar", :toolbar,
     [
       {:tap, ["tb-own-i-idle"]},
       {:tap, ["tb-kinds-bold"]},
       {:tap, ["tb-kinds-find"]},
       {:type, ["beam"]},
       {:hold, ["tb-hint-undo"]},
       {:scroll_into_view, ["tb-scr"]},
       {:drag, ["tb-scr-scroll", {-150, 0}]},
       {:tap, ["tb-more-overflow"]}
     ]},
    {"tooltip", :tooltip,
     [
       {:tap_xy, [10, 400]},
       {:tap, ["dismiss-soft-open"]},
       {:tap, ["tip-copy-trigger"]},
       {:hold, ["tip-copy-trigger"]},
       {:scroll_into_view, ["side-top-trigger"]}
     ]},
    {"tree", :tree,
     [
       {:tap, ["tree-row-lib/mishka_mob"]},
       {:tap, ["tree-row-lib/mishka_mob/app.ex"]},
       {:tap, ["cascade-check-lib"]},
       {:tap, ["multi-row-ada"]},
       {:hold, ["multi-row-fen"]},
       {:tap, ["async-row-assets"]}
     ]},
    {"tree_select", :tree_select,
     [
       {:tap, ["ts-file-trigger-closed"]},
       {:tap, ["ts-file-tree-toggle-lib"]},
       {:tap, ["ts-file-tree-toggle-lib"]},
       {:tap, ["ts-file-tree-row-lib/app.ex"]},
       {:tap, ["ts-team-trigger-closed"]},
       {:tap, ["ts-team-tree-row-ana"]}
     ]},
    {"anchor", :nav_link, [{:scroll_page, [{:page, 3}]}, {:scroll_page, [{:page, 4}]}]},
    {"burger", :toolbar, [{:scroll_page, [{:page, 2}]}, {:scroll_page, [{:page, 3}]}]},
    {"close_button", :action_icon, [{:scroll_page, [{:page, 1}]}, {:scroll_page, [{:page, 2}]}]},
    {"dock_item", :dock, [{:scroll_page, [{:page, 1}]}]},
    {"fieldset", :field, [{:scroll_page, [{:page, 2}]}, {:scroll_page, [{:page, 3}]}]},
    {"floating_indicator", :floating_window,
     [
       {:scroll_page, [{:page, 2}]},
       {:scroll_page, [{:page, 3}]}
     ]},
    {"marquee", :theme_icon, [{:scroll_page, [{:page, 3}]}, {:scroll_page, [{:page, 4}]}]},
    {"mask_input", :otp_field, [{:scroll_page, [{:page, 2}]}, {:scroll_page, [{:page, 3}]}]},
    {"menubar", :nav_link, [{:scroll_page, [{:page, 4}]}, {:scroll_page, [{:page, 5}]}]},
    {"navigation_menu", :nav_link, [{:scroll_page, [{:page, 5}]}, {:scroll_page, [{:page, 6}]}]},
    {"number_formatter", :json_input,
     [
       {:scroll_page, [{:page, 1}]},
       {:scroll_page, [{:page, 2}]}
     ]},
    {"pills_input", :autocomplete, [{:scroll_page, [{:page, 1}]}, {:scroll_page, [{:page, 2}]}]},
    {"scroller", :preview_card,
     [
       {:scroll_into_view, ["gallery"]},
       {:drag, ["gallery", {-160, 0}]},
       {:drag, ["gallery", {160, 0}]}
     ]},
    {"visually_hidden", :nav_link, [{:scroll_page, [{:page, 6}]}, {:scroll_page, [{:page, 7}]}]}
  ]

  for {name, slug, steps} <- @components do
    @tag timeout: 240_000
    test "capture " <> name do
      capture(unquote(name), unquote(slug), unquote(Macro.escape(steps)))
    end
  end

  defp capture(name, slug, steps) do
    case System.get_env("MOB_CAPTURE_DIR") do
      nil ->
        IO.puts("capture #{name}: MOB_CAPTURE_DIR unset, skipping")
        :ok

      dir ->
        if in_shard?(name) do
          IO.puts("capture #{name} (#{slug}) -> #{dir}")
          run_capture(dir, name, slug, steps)
        else
          :ok
        end
    end
  end

  defp in_shard?(name) do
    case System.get_env("MOB_CAPTURE_SHARD") do
      nil ->
        true

      shard ->
        [i, n] = shard |> String.split("/") |> Enum.map(&String.to_integer/1)
        index = Enum.find_index(@components, fn {n_, _, _} -> n_ == name end)
        rem(index, n) == i - 1
    end
  end

  defp run_capture(dir, name, slug, steps) do
    out = Path.join(dir, name)
    File.mkdir_p!(out)
    fresh_page(slug)
    shot(out, "01-open")

    steps
    |> Enum.with_index(2)
    |> Enum.each(fn {step, n} ->
      run_step(dir, name, step)
      shot(out, String.pad_leading(Integer.to_string(n), 2, "0") <> "-step")
    end)

    scroll_page({:page, 1})
    shot(out, "90-scroll-1")
    scroll_page(:bottom)
    shot(out, "91-scroll-bottom")
    :ok
  rescue
    e ->
      log_failure(dir, name, Exception.message(e))
      # Whatever is on screen when it broke is the best diagnosis; a failed
      # fresh_page otherwise leaves zero PNGs and no clue.
      failed_out = Path.join(dir, name)
      File.mkdir_p!(failed_out)
      shot(failed_out, "00-failed")
      :ok
  end

  defp run_step(dir, name, {fun, args}) do
    apply(if(fun == :swipe_rel, do: __MODULE__, else: MishkaMob.Device), fun, args)
  rescue
    e -> log_failure(dir, name, "#{fun}: " <> Exception.message(e))
  catch
    kind, reason -> log_failure(dir, name, "#{fun}: #{kind} #{inspect(reason)}")
  end

  # A swipe by screen fractions, for the one page with no tags (Slider).
  def swipe_rel(x1, y1, x2, y2) do
    %{width: w, height: h} = screen()
    swipe({w * x1, h * y1}, {w * x2, h * y2})
  end

  # A real PNG (magic bytes), not just a big reply: a blank/black frame
  # compresses under any size floor, and adb can print errors to stdout.
  # Retry a few times; a transient screencap failure must not zero a shard.
  defp shot(out, label, attempts \\ 3) do
    Process.sleep(700)
    serial = System.get_env("ANDROID_SERIAL", "emulator-5554")

    result =
      try do
        System.cmd("adb", ["-s", serial, "exec-out", "screencap", "-p"],
          stderr_to_stdout: false
        )
      rescue
        e -> {Exception.message(e), -1}
      end

    case result do
      {<<137, 80, 78, 71, _::binary>> = png, 0} when byte_size(png) > 1_000 ->
        File.write!(Path.join(out, label <> ".png"), png)

      {png, status} when attempts > 1 ->
        IO.puts(
          "screencap #{label}: status #{status}, #{byte_size(png)} bytes, retrying"
        )

        shot(out, label, attempts - 1)

      {png, status} ->
        File.write!(
          Path.join(out, label <> ".failed.txt"),
          "screencap status #{status}, #{byte_size(png)} bytes, " <>
            "head: #{inspect(binary_part(png, 0, min(byte_size(png), 120)))}"
        )
    end
  end

  defp log_failure(dir, name, message) do
    File.mkdir_p!(dir)
    File.write!(Path.join(dir, "failures.log"), name <> ": " <> message <> "\n", [:append])
  end
end
