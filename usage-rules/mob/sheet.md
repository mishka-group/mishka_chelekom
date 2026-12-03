# sheet (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/sheet

A bottom sheet: scrim, paper, a close disc and centred title, a scrolling body and a slot for the
sheet's one commit. See [README](README.md) for the rules every Mob component shares.

## Generate
`mix mishka.ui.gen.mob sheet` → `lib/<app>/components/sheet.ex`, tag `<Sheet />`. With
`--module-prefix mishka_` it is `<MishkaSheet />`. Needs `close_button` (and its `action_icon`).

## What it renders

```
box  fill_width, fill_height, background :background
├── box  the scrim (scrim_color, default 0x6B1A1917)
└── box  align: :bottom, fill
    ├── box  height 40, the paper colour — the notch the sheet's radius sits on
    └── scroll                       ← so a tall sheet keeps its tail
        └── column  paper, radius 26, padding 21/21/40/34
            ├── column  header: row [close disc · title centred · 36pt hole] · spacer 20
            ├── body
            └── commit
```

The body is inside a `Scroll` by design: a bottom-anchored column taller than the window loses its
tail silently on a device — a commit button that is laid out past the edge and never drawn. `Scroll`
reports `min(content, available)`, so a sheet that fits is untouched.

## Fonts

Text nodes take Mob's `font` key; `font_family` on a Text is ignored by Mob's renderer. The
`font_family` prop is mapped to `font` for the header title.
