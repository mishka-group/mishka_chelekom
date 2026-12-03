defmodule MishkaMob.Showcase.Components.ListRow do
  @moduledoc """
  Gallery entry for `MishkaMob.Components.MishkaListRow`.
  """
  use MishkaMob.Showcase.Page

  import Mob.Sigil

  alias MishkaMob.Showcase.Example

  @impl true
  def entry do
    %{
      slug: :list_row,
      name: "List Row",
      category: "Data display",
      order: 8,
      description: "An icon or node, a title, a second line and a trailing control."
    }
  end

  @impl true
  def mount(socket), do: Mob.Socket.assign(socket, :tapped, "none")

  @impl true
  def handle(:tap_row, socket), do: Mob.Socket.assign(socket, :tapped, "Settings")

  def handle(_tag, socket), do: socket

  @impl true
  def examples do
    [
      %Example{
        title: "A settings row",
        description:
          "A glyph, a title, a muted line and a chevron. The row decides no colour " <>
            "and no size of its own; everything here is a prop.",
        code: ~S"""
        <MishkaListRow
          icon="settings"
          icon_size={20}
          icon_color={:on_surface}
          title="Settings"
          sub="Account, appearance, data"
          title_weight={:semibold}
          sub_color={:muted}
          text_gap={3}
          trailing="›"
          trailing_size={:lg}
          trailing_color={:muted}
          padding_top={14}
          padding_bottom={14}
          on_tap={:open_settings}
        />
        """,
        render: fn _assigns ->
          # The gallery ships no icon font, so the live preview draws a node in
          # the leading slot — the same slot `icon` fills in an app that has
          # one. The code above is the call an app makes.
          gear = ~MOB(<Text text="⚙️" text_size={18} />)

          MishkaMob.Components.MishkaListRow.list_row(%{
            leading: gear,
            title: "Settings",
            sub: "Account, appearance, data",
            title_weight: :semibold,
            sub_color: :muted,
            text_gap: 3,
            trailing: "›",
            trailing_size: :lg,
            trailing_color: :muted,
            padding_top: 14,
            padding_bottom: 14
          })
        end
      },
      %Example{
        title: "A row with a node for its leading slot",
        description:
          "`leading` takes any node and wins over `icon` — an avatar, a badge, a " <>
            "themed icon tile. A trailing control can be a node too, not just a string.",
        code: ~S"""
        <MishkaListRow
          leading={avatar}
          title="Ada Lovelace"
          sub="Mathematician"
          title_weight={:bold}
          trailing={switch}
          on_tap={:open_profile}
        />
        """,
        render: fn _assigns ->
          avatar = ~MOB"""
          <Box width={36} height={36} corner_radius={18} background={:surface_raised} />
          """

          trailing = ~MOB"""
          <Box id="lr-switch" width={40} height={22} corner_radius={11} background={:primary} />
          """

          assigns = %{avatar: avatar, trailing: trailing}

          ~MOB"""
          <MishkaListRow
            leading={@avatar}
            title="Ada Lovelace"
            sub="Mathematician"
            title_weight={:bold}
            trailing={@trailing}
          />
          """
        end
      },
      %Example{
        title: "Tap it and it answers the screen",
        description:
          "`on_tap` takes a bare tag; the component widens it to the `{pid, tag}` " <>
            "pair the renderer registers. A disabled row carries no handler at all.",
        code: ~S"""
        <MishkaListRow id="lr-row" title="Tap this row" on_tap={:tap_row} />

        def handle({:tap, :tap_row}, socket) do
          Mob.Socket.assign(socket, :tapped, "Settings")
        end
        """,
        render: fn assigns ->
          tapped = Map.get(assigns, :tapped, "none")

          row =
            MishkaMob.Components.MishkaListRow.list_row(%{
              id: "lr-row",
              title: "Tap this row",
              on_tap: :tap_row,
              trailing: "›"
            })

          assigns = %{tapped: tapped, row: row}

          ~MOB"""
          <Column fill_width={true}>
            {@row}
            <Spacer size={8} />
            <Text text={"Tapped: " <> @tapped} text_size={:sm} text_color={:muted} />
          </Column>
          """
        end
      }
    ]
  end

  @impl true
  def props do
    [
      %{name: "title", type: "string", default: "nil", description: "The bold line."},
      %{name: "sub", type: "string", default: "nil", description: "The second line."},
      %{
        name: "leading",
        type: "node",
        default: "nil",
        description: "Leading slot; wins over icon."
      },
      %{name: "icon", type: "string", default: "nil", description: "Leading glyph string."},
      %{
        name: "trailing",
        type: "node / string",
        default: "nil",
        description: "Trailing control."
      },
      %{name: "title_weight", type: "atom", default: "unset", description: "Title weight."},
      %{name: "sub_color", type: "token", default: "unset", description: "Second line colour."},
      %{
        name: "on_tap",
        type: "event tag",
        default: "unset",
        description: "Makes the row one target."
      },
      %{name: "disabled", type: "boolean", default: "false", description: "Wires no handler."}
    ]
  end
end
