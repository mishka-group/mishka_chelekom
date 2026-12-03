# list_row (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/list-row

An icon or any leading node, a title, a second line and a trailing control — the row a settings
list is made of. See [README](README.md) for the rules every Mob component shares.

## Generate
`mix mishka.ui.gen.mob list_row` → `lib/<app>/components/list_row.ex`, tag `<ListRow />`. With
`--module-prefix mishka_` it is `<MishkaListRow />`.

## What it renders

```
row  fill_width, align: :center, on_tap / on_long_press
├── leading node   (or a Text glyph when `icon` is given)
├── spacer 13      (only when a leading slot exists)
├── column weight 1
│   ├── text  title   :base, :semibold, :on_surface, 1 line
│   ├── spacer 3      (only when a sub exists)
│   └── text  sub     :sm, :muted, 1 line
├── spacer 12      (only when a trailing slot exists)
└── trailing node or text
```

No background and no rule: put rows in `MishkaCard` and separate them with `MishkaSeparator`.

## Fonts

Text nodes take Mob's `font` key, never `font_family`. A `font_family` prop on a Text is ignored by
Mob's renderer — the component reads `icon_font` and puts it on the glyph as `font`.

## Events

`on_tap` / `on_long_press` accept a bare tag or `{pid, tag}`; `Event.handler/1` widens the bare form.
`disabled: true` wires neither.

```elixir
~MOB"""
<MishkaCard>
  <MishkaListRow
    icon="settings"
    icon_font="symbols"
    title="Settings"
    sub="Account, appearance, data"
    trailing="›"
    on_tap={:open_settings}
  />
</MishkaCard>
"""
```
