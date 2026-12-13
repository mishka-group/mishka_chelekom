defmodule MishkaMob.Components.MishkaScrollArea do
  @moduledoc """
  Native Mob port of Mishka Chelekom's **headless Scroll Area** — a bounded
  region whose content scrolls.

  Wraps Mob's native `Scroll`, so the platform supplies momentum, overscroll,
  rubber-banding and the scrollbar. The web component exists mainly to *replace*
  the browser's scrollbar with a styled one; there is nothing to replace here,
  and a hand-drawn scrollbar would be worse than the real one.

  ## A scroll area needs a bound

  Content only scrolls if the viewport is smaller than it, so a vertical scroll
  area inside an already-scrolling page needs a `height`. Without one it simply
  grows to fit its content and never scrolls — which looks like the component is
  broken when it is doing exactly what it was told. `height` is therefore a
  first-class prop and the showcase always sets it.

  ## `orientation: "both"` is not ported

  Compose's `Scroll` scrolls one axis; nesting a horizontal scroller inside a
  vertical one is what two-axis content actually needs, and that is the caller's
  composition rather than a prop. The web component's third value is dropped
  rather than silently behaving like `:vertical`.

  ## Props

  | Prop | Values | Default | Meaning |
  |------|--------|---------|---------|
  | `orientation` | `:vertical` `:horizontal` | `:vertical` | Scroll axis. |
  | `height` | number | `nil` | Viewport height. Required for a vertical scroller to scroll at all. |
  | `id` | string | `nil` | Registers the scroller so it can be scrolled by id. |
  | `background` | color token / ARGB int | `nil` | Viewport fill. |
  | `padding` | spacing token / number | `nil` | Padding inside the viewport. |
  | `corner_radius` | radius token / number | `nil` | Rounds the viewport. |
  | `lazy` | boolean | `false` | Let Mob compose only the rows on screen. |
  | `on_end_reached` | event tag | — | Sent as `{:tap, tag}` when the last row scrolls into view. Vertical only; see below. |
  | `fill_width` | boolean | unset | The scroller spans its parent. |
  | `accessibility_id` | string | unset | Native testTag on the scroller. |

  Not ported: the `*_class` attrs, which style a scrollbar the platform owns.

  ## `height` is a no-op on iOS

  The bound is a Box carrying `height` and `fill_width` but no `width`, and
  iOS's `MobBox` applies `fixedHeight` only in the branch it takes when a width
  IS set. So on iOS the viewport is unbounded and a vertical scroll area does
  not scroll at all — which is exactly the failure the section above warns
  about, except that there setting `height` fixes it and here it cannot.
  `IOS_TODO.md` item 1 covers the underlying bug. Android honours the prop.

  ## Pagination

  Only Mob's `lazy_list` fires `on_end_reached` (iOS `MobLazyList`, Android
  `MobLazyList`); a `Scroll` carrying it never sends anything. So a vertical
  area with `on_end_reached` renders as a `lazy_list` whose rows are the
  children: pass one child per row, not a single Column. `lazy_list` has no
  horizontal form, so a horizontal area ignores `on_end_reached`.

  ## Scrolling it from a handler

  An `id` registers the native scroll view so a screen can move it without a
  finger — see `MishkaMob.Components.MishkaScroller.nudge/3`, which is what the
  scroller's arrows call.

  **Documentation:** https://mishka.tools/chelekom/docs/mob/scroll-area
  """

  import Mob.Sigil

  alias MishkaMob.Components.Event

  @doc "Composite expander (`<MishkaScrollArea>`). Children are the content."
  @spec expand(map(), [map()], map()) :: map()
  def expand(props, children, _ctx), do: scroll_area(props, children)

  @doc """
  The scroll-area node.

      scroll_area([height: 220], long_list())
      scroll_area([orientation: :horizontal], wide_row())
  """
  @spec scroll_area(map() | keyword(), [map()]) :: map()
  def scroll_area(props \\ %{}, content \\ []) do
    props = Map.new(props)

    axis =
      if Map.get(props, :orientation) in [:horizontal, "horizontal"],
        do: "horizontal",
        else: nil

    end_reached = if axis, do: nil, else: Event.handler(Map.get(props, :on_end_reached))

    scroller =
      if end_reached do
        %{type: :lazy_list, props: %{on_end_reached: end_reached}, children: List.wrap(content)}
      else
        ~MOB"""
        <Scroll>
          {content}
        </Scroll>
        """
        |> put(:axis, axis)
        |> put(:lazy, Map.get(props, :lazy))
      end
      |> put(:fill_width, Map.get(props, :fill_width))
      |> put(:accessibility_id, Map.get(props, :accessibility_id))
      |> put(:id, Map.get(props, :id))

    # `lazy` and `on_end_reached` describe the scroller itself; `fill_width` and
    # `accessibility_id` describe the node the caller is handed, which is the
    # Scroll when nothing was wrapped and the Box around it when something was.
    wrap(scroller, props)
    |> put(:fill_width, Map.get(props, :fill_width))
    |> put(:accessibility_id, Map.get(props, :accessibility_id))
  end

  # The Scroll itself takes no size or decoration, so a bounded, decorated area
  # is a Box around it. Skipped entirely when nothing was asked for, so the
  # common case stays a single node.
  defp wrap(scroller, props) do
    box_props =
      %{}
      |> maybe(:height, Map.get(props, :height))
      |> maybe(:background, Map.get(props, :background))
      |> maybe(:padding, Map.get(props, :padding))
      |> maybe(:corner_radius, Map.get(props, :corner_radius))

    if box_props == %{} do
      scroller
    else
      %{
        type: :box,
        props: Map.put(box_props, :fill_width, true),
        children: [scroller]
      }
    end
  end

  defp put(node, _key, nil), do: node
  defp put(node, key, value), do: %{node | props: Map.put(node.props, key, value)}

  defp maybe(map, _key, nil), do: map
  defp maybe(map, key, value), do: Map.put(map, key, value)
end
