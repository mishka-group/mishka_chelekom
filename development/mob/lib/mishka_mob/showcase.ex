defmodule MishkaMob.Showcase do
  @moduledoc """
  Registry for the component gallery.

  Each showcased component is a page: a module that `use MishkaMob.Showcase.Page`
  (the contract) and returns its examples as a list of
  `#{inspect(__MODULE__)}.Example`. Register the pages at boot (see
  `MishkaMob.App.on_start/0`). The generic `GalleryScreen` and `ComponentScreen`
  read this registry — so **adding a component to the gallery is one module +
  one register call, no new screen**.
  """

  @pt_key {__MODULE__, :components}

  defmodule Example do
    @moduledoc """
    One showcased example: a `title`, a short `description`, the `code` to show
    (a plain string — device builds ship no source to read), and a `render`
    function returning the live preview node.
    """
    @enforce_keys [:title, :render]
    defstruct [:title, :description, :code, :render]

    @type t :: %__MODULE__{
            title: String.t(),
            description: String.t() | nil,
            code: String.t() | nil,
            render: (map() -> map())
          }
  end

  @doc "Register a showcase component module. Overwrites any prior registration for its slug."
  @spec register(module()) :: :ok
  def register(module) when is_atom(module) do
    slug = module.entry().slug
    :persistent_term.put(@pt_key, Map.put(components(), slug, module))
    :ok
  end

  # ── The catalog ─────────────────────────────────────────────────────────────
  #
  # One entry per ported Chelekom component, and the single place that grows as
  # the port advances: `MishkaMob.App.on_start/0` and the test suite both call
  # `register_all/0`, so neither can drift from the other.
  #
  # The composite tag is what lets an app write `<MishkaDrawer>` in `~MOB`.
  # Our own code calls the component's function instead, because a tag outside
  # Mob's whitelist warns and `--warnings-as-errors` treats that as a failure.
  #
  # An entry is `{showcase, tag, component}`, or `{showcase, tag, component,
  # extras}` where `extras` is a `[{tag, component}]` list. Several Chelekom
  # components are close enough to share one gallery page — a close button is an
  # action icon with a ✕, a burger is a toolbar control — but each is still its
  # own module and still deserves its own tag, so the fourth element registers
  # the companions the page documents.
  @catalog [
    {MishkaMob.Showcase.Components.Drawer, :mishka_drawer, MishkaMob.Components.MishkaDrawer},
    {MishkaMob.Showcase.Components.Accordion, :mishka_accordion,
     MishkaMob.Components.MishkaAccordion},
    {MishkaMob.Showcase.Components.Separator, :mishka_separator,
     MishkaMob.Components.MishkaSeparator},
    {MishkaMob.Showcase.Components.Switch, :mishka_switch, MishkaMob.Components.MishkaSwitch},
    {MishkaMob.Showcase.Components.Progress, :mishka_progress,
     MishkaMob.Components.MishkaProgress},
    {MishkaMob.Showcase.Components.Meter, :mishka_meter, MishkaMob.Components.MishkaMeter},
    {MishkaMob.Showcase.Components.Heatmap, :mishka_heatmap, MishkaMob.Components.MishkaHeatmap},
    {MishkaMob.Showcase.Components.StatBar, :mishka_stat_bar, MishkaMob.Components.MishkaStatBar},
    {MishkaMob.Showcase.Components.NotificationPreview, :mishka_notification_preview,
     MishkaMob.Components.MishkaNotificationPreview},
    {MishkaMob.Showcase.Components.BarChart, :mishka_bar_chart,
     MishkaMob.Components.MishkaBarChart},
    {MishkaMob.Showcase.Components.Collapsible, :mishka_collapsible,
     MishkaMob.Components.MishkaCollapsible},
    {MishkaMob.Showcase.Components.Avatar, :mishka_avatar, MishkaMob.Components.MishkaAvatar},
    {MishkaMob.Showcase.Components.Slider, :mishka_slider, MishkaMob.Components.MishkaSlider},
    {MishkaMob.Showcase.Components.Dialog, :mishka_dialog, MishkaMob.Components.MishkaDialog},
    {MishkaMob.Showcase.Components.AlertDialog, :mishka_alert_dialog,
     MishkaMob.Components.MishkaAlertDialog},
    {MishkaMob.Showcase.Components.Tabs, :mishka_tabs, MishkaMob.Components.MishkaTabs},
    {MishkaMob.Showcase.Components.Chip, :mishka_chip, MishkaMob.Components.MishkaChip},
    {MishkaMob.Showcase.Components.Card, :mishka_card, MishkaMob.Components.MishkaCard},
    {MishkaMob.Showcase.Components.Calendar, :mishka_calendar,
     MishkaMob.Components.MishkaCalendar},
    {MishkaMob.Showcase.Components.Pill, :mishka_pill, MishkaMob.Components.MishkaPill},
    {MishkaMob.Showcase.Components.Rating, :mishka_rating, MishkaMob.Components.MishkaRating},
    {MishkaMob.Showcase.Components.TextInput, :mishka_text_input,
     MishkaMob.Components.MishkaTextInput},
    {MishkaMob.Showcase.Components.ListItem, :mishka_list_item,
     MishkaMob.Components.MishkaListItem},
    {MishkaMob.Showcase.Components.ListRow, :mishka_list_row, MishkaMob.Components.MishkaListRow},
    {MishkaMob.Showcase.Components.SectionLabel, :mishka_section_label,
     MishkaMob.Components.MishkaSectionLabel},
    {MishkaMob.Showcase.Components.PageHeader, :mishka_page_header,
     MishkaMob.Components.MishkaPageHeader},
    {MishkaMob.Showcase.Components.Paragraph, :mishka_paragraph,
     MishkaMob.Components.MishkaParagraph},
    {MishkaMob.Showcase.Components.Sheet, :mishka_sheet, MishkaMob.Components.MishkaSheet},
    {MishkaMob.Showcase.Components.Icon, :mishka_icon, MishkaMob.Components.MishkaIcon},
    {MishkaMob.Showcase.Components.BackPill, :mishka_back_pill,
     MishkaMob.Components.MishkaBackPill},
    {MishkaMob.Showcase.Components.Dock, :mishka_dock, MishkaMob.Components.MishkaDock,
     [mishka_dock_item: MishkaMob.Components.MishkaDockItem]},
    {MishkaMob.Showcase.Components.Mark, :mishka_mark, MishkaMob.Components.MishkaMark},
    {MishkaMob.Showcase.Components.Highlight, :mishka_highlight,
     MishkaMob.Components.MishkaHighlight},
    {MishkaMob.Showcase.Components.Checkbox, :mishka_checkbox,
     MishkaMob.Components.MishkaCheckbox},
    {MishkaMob.Showcase.Components.Radio, :mishka_radio, MishkaMob.Components.MishkaRadio},
    {MishkaMob.Showcase.Components.RadioGroup, :mishka_radio_group,
     MishkaMob.Components.MishkaRadioGroup},
    {MishkaMob.Showcase.Components.CheckboxGroup, :mishka_checkbox_group,
     MishkaMob.Components.MishkaCheckboxGroup},
    {MishkaMob.Showcase.Components.Toggle, :mishka_toggle, MishkaMob.Components.MishkaToggle},
    {MishkaMob.Showcase.Components.ToggleGroup, :mishka_toggle_group,
     MishkaMob.Components.MishkaToggleGroup},
    {MishkaMob.Showcase.Components.SegmentedControl, :mishka_segmented_control,
     MishkaMob.Components.MishkaSegmentedControl},
    {MishkaMob.Showcase.Components.EmptyState, :mishka_empty_state,
     MishkaMob.Components.MishkaEmptyState},
    {MishkaMob.Showcase.Components.Spoiler, :mishka_spoiler, MishkaMob.Components.MishkaSpoiler},
    {MishkaMob.Showcase.Components.ActionIcon, :mishka_action_icon,
     MishkaMob.Components.MishkaActionIcon,
     [mishka_close_button: MishkaMob.Components.MishkaCloseButton]},
    {MishkaMob.Showcase.Components.ScrollArea, :mishka_scroll_area,
     MishkaMob.Components.MishkaScrollArea},
    {MishkaMob.Showcase.Components.Code, :mishka_code, MishkaMob.Components.MishkaCode},
    {MishkaMob.Showcase.Components.Toast, :mishka_toast, MishkaMob.Components.MishkaToast},
    {MishkaMob.Showcase.Components.Popover, :mishka_popover, MishkaMob.Components.MishkaPopover},
    {MishkaMob.Showcase.Components.Menu, :mishka_menu, MishkaMob.Components.MishkaMenu},
    {MishkaMob.Showcase.Components.Tooltip, :mishka_tooltip, MishkaMob.Components.MishkaTooltip},
    {MishkaMob.Showcase.Components.ContextMenu, :mishka_context_menu,
     MishkaMob.Components.MishkaContextMenu},
    {MishkaMob.Showcase.Components.Toolbar, :mishka_toolbar, MishkaMob.Components.MishkaToolbar,
     [mishka_burger: MishkaMob.Components.MishkaBurger]},
    {MishkaMob.Showcase.Components.ColorSwatch, :mishka_color_swatch,
     MishkaMob.Components.MishkaColorSwatch},
    {MishkaMob.Showcase.Components.LoadingOverlay, :mishka_loading_overlay,
     MishkaMob.Components.MishkaLoadingOverlay},
    {MishkaMob.Showcase.Components.Skeleton, :mishka_skeleton,
     MishkaMob.Components.MishkaSkeleton},
    {MishkaMob.Showcase.Components.SemiCircleProgress, :mishka_semi_circle_progress,
     MishkaMob.Components.MishkaSemiCircleProgress},
    {MishkaMob.Showcase.Components.RollingNumber, :mishka_rolling_number,
     MishkaMob.Components.MishkaRollingNumber},
    {MishkaMob.Showcase.Components.PreviewCard, :mishka_preview_card,
     MishkaMob.Components.MishkaPreviewCard,
     [mishka_scroller: MishkaMob.Components.MishkaScroller]},
    {MishkaMob.Showcase.Components.ThemeIcon, :mishka_theme_icon,
     MishkaMob.Components.MishkaThemeIcon, [mishka_marquee: MishkaMob.Components.MishkaMarquee]},
    {MishkaMob.Showcase.Components.Field, :mishka_field, MishkaMob.Components.MishkaField,
     [mishka_fieldset: MishkaMob.Components.MishkaFieldset]},
    {MishkaMob.Showcase.Components.NumberField, :mishka_number_field,
     MishkaMob.Components.MishkaNumberField},
    {MishkaMob.Showcase.Components.OtpField, :mishka_otp_field,
     MishkaMob.Components.MishkaOtpField,
     [mishka_mask_input: MishkaMob.Components.MishkaMaskInput]},
    {MishkaMob.Showcase.Components.TagsInput, :mishka_tags_input,
     MishkaMob.Components.MishkaTagsInput},
    {MishkaMob.Showcase.Components.Select, :mishka_select, MishkaMob.Components.MishkaSelect},
    {MishkaMob.Showcase.Components.Combobox, :mishka_combobox,
     MishkaMob.Components.MishkaCombobox},
    {MishkaMob.Showcase.Components.Autocomplete, :mishka_autocomplete,
     MishkaMob.Components.MishkaAutocomplete,
     [mishka_pills_input: MishkaMob.Components.MishkaPillsInput]},
    {MishkaMob.Showcase.Components.HueSlider, :mishka_hue_slider,
     MishkaMob.Components.MishkaHueSlider},
    {MishkaMob.Showcase.Components.AlphaSlider, :mishka_alpha_slider,
     MishkaMob.Components.MishkaAlphaSlider},
    {MishkaMob.Showcase.Components.AngleSlider, :mishka_angle_slider,
     MishkaMob.Components.MishkaAngleSlider},
    {MishkaMob.Showcase.Components.ColorPicker, :mishka_color_picker,
     MishkaMob.Components.MishkaColorPicker},
    {MishkaMob.Showcase.Components.ColorInput, :mishka_color_input,
     MishkaMob.Components.MishkaColorInput},
    {MishkaMob.Showcase.Components.Tree, :mishka_tree, MishkaMob.Components.MishkaTree},
    {MishkaMob.Showcase.Components.TreeSelect, :mishka_tree_select,
     MishkaMob.Components.MishkaTreeSelect},
    {MishkaMob.Showcase.Components.Splitter, :mishka_splitter,
     MishkaMob.Components.MishkaSplitter},
    {MishkaMob.Showcase.Components.OverflowList, :mishka_overflow_list,
     MishkaMob.Components.MishkaOverflowList},
    {MishkaMob.Showcase.Components.JsonInput, :mishka_json_input,
     MishkaMob.Components.MishkaJsonInput,
     [mishka_number_formatter: MishkaMob.Components.MishkaNumberFormatter]},
    {MishkaMob.Showcase.Components.NavLink, :mishka_nav_link, MishkaMob.Components.MishkaNavLink,
     [
       mishka_anchor: MishkaMob.Components.MishkaAnchor,
       mishka_menubar: MishkaMob.Components.MishkaMenubar,
       mishka_navigation_menu: MishkaMob.Components.MishkaNavigationMenu,
       mishka_visually_hidden: MishkaMob.Components.MishkaVisuallyHidden
     ]},
    {MishkaMob.Showcase.Components.FloatingWindow, :mishka_floating_window,
     MishkaMob.Components.MishkaFloatingWindow,
     [mishka_floating_indicator: MishkaMob.Components.MishkaFloatingIndicator]}
  ]

  # Primitive node types this app renders ITSELF in MobBridge.kt, which mob's own
  # whitelist does not know about.
  #
  # Unlike a composite or a slot tag these are never written as `<Anchored>` in
  # ~MOB — the components emit them as raw maps, the way mishka_popover.ex
  # already emits its layout plumbing — so the sigil never sees them. This list
  # exists for one reason: `Mob.ScreenCase.assert_renderable/2` bakes its
  # renderable types out of priv/tags/*.txt at mob's compile time and flunks
  # anything outside that list, so without it every test touching a popover
  # would fail on an unknown node type.
  @native_tags [:anchored]

  @doc false
  def native_tags, do: @native_tags

  # Slot tags — the native analogue of a Chelekom `<:slot>`. A parent's expand/3
  # matches them on :type among its children and consumes them, so unlike a
  # composite they have no module, no expander and no generator files. They are
  # still TAGS, though, and the sigil validates every tag against Mob's
  # whitelist — so mix.exs reads this list and whitelists them alongside the
  # composites. Without it every use warns, and this project builds with
  # --warnings-as-errors.
  @slot_tags [
    :mishka_accordion_item,
    :mishka_alert_dialog_action,
    :mishka_card_actions,
    :mishka_card_figure,
    :mishka_card_title,
    :mishka_checkbox_group_item,
    :mishka_dialog_trigger,
    :mishka_drawer_footer,
    :mishka_drawer_trigger,
    :mishka_floating_window_handle,
    :mishka_popover_arrow,
    :mishka_popover_close,
    :mishka_popover_description,
    :mishka_popover_title,
    :mishka_popover_trigger,
    :mishka_preview_card_trigger,
    :mishka_radio_group_option,
    :mishka_segmented_control_option,
    :mishka_select_option,
    :mishka_toggle_group_item,
    :mishka_toolbar_button,
    :mishka_toolbar_input,
    :mishka_toolbar_link,
    :mishka_toolbar_separator,
    :mishka_tree_node,
    :mishka_dialog_description,
    :mishka_dialog_footer,
    :mishka_dialog_title,
    :mishka_menu_checkbox,
    :mishka_menu_item,
    :mishka_menu_label,
    :mishka_menu_radio,
    :mishka_menu_separator,
    :mishka_menu_submenu,
    :mishka_tab,
    :mishka_empty_state_actions,
    :mishka_empty_state_indicator,
    :mishka_toast_close,
    :mishka_toast_item
  ]

  @doc "Every slot tag — a child tag consumed by its parent composite's `expand/3`."
  @spec slot_tags() :: [atom()]
  def slot_tags, do: @slot_tags

  @doc "Every showcase component module, in catalog order."
  @spec modules() :: [module()]
  def modules, do: Enum.map(@catalog, &elem(&1, 0))

  @doc "Every `{tag, module}` composite pairing, for `Mob.Composite.register/2`."
  @spec composites() :: [{atom(), module()}]
  def composites, do: Enum.flat_map(@catalog, &entry_composites/1)

  defp entry_composites({_showcase, tag, component}), do: [{tag, component}]
  defp entry_composites({_showcase, tag, component, extras}), do: [{tag, component} | extras]

  @doc """
  Register every composite tag and gallery entry. Called from
  `MishkaMob.App.on_start/0` at boot and from the tests.
  """
  @spec register_all() :: :ok
  def register_all do
    Enum.each(composites(), fn {tag, module} ->
      Mob.Composite.register(tag, {module, :expand})
    end)

    Enum.each(modules(), &register/1)
  end

  @doc "The raw `%{slug => module}` registry."
  @spec components() :: %{atom() => module()}
  def components, do: :persistent_term.get(@pt_key, %{})

  @doc false
  def reset, do: :persistent_term.put(@pt_key, %{})

  @doc "All entries (each augmented with `:module`), sorted by category then order then name."
  @spec all() :: [map()]
  def all do
    components()
    |> Map.values()
    |> Enum.map(&with_module/1)
    |> Enum.sort_by(&{new_last(&1), &1.category, Map.get(&1, :order, 0), &1.name})
  end

  # A component declares `order: 900` or higher to sit at the END of the home
  # grid whatever its category — the newest additions are the ones a reader is
  # looking for, and sorting by category alone buries them midway down a page
  # with no "new" marker.
  defp new_last(%{order: order}) when is_integer(order) and order >= 900, do: 1
  defp new_last(_entry), do: 0

  @doc "Entries grouped `[{category, [entry, ...]}, ...]`, categories alphabetical."
  @spec by_category() :: [{String.t(), [map()]}]
  def by_category do
    all()
    |> Enum.group_by(& &1.category)
    |> Enum.sort_by(fn {category, _} -> category end)
  end

  @doc "The entry (with `:module`) for a slug, or `nil`."
  @spec get(atom()) :: map() | nil
  def get(slug) do
    case Map.get(components(), slug) do
      nil -> nil
      module -> with_module(module)
    end
  end

  defp with_module(module), do: Map.put(module.entry(), :module, module)
end
