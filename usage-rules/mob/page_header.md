# page_header (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/page-header

A display title and the mono line under it, with an optional trailing control. See
[README](README.md) for the rules every Mob component shares.

## Generate
`mix mishka.ui.gen.mob page_header` → `lib/<app>/components/page_header.ex`, tag `<PageHeader />`.
With `--module-prefix mishka_` it is `<MishkaPageHeader />`.

## What it renders

```
row  fill_width, align: :center
├── column weight 1
│   ├── text  title (:xl, :bold, :on_surface, max_lines 2, tracking -0.03)
│   ├── spacer 5      (only when a subtitle exists)
│   └── text  subtitle (:sm, :muted, 1 line, `font`)
└── trailing node
```

The title grows with the system font size, uncapped: Mob has no per-node cap on font scaling. At
Android's largest settings a 28sp title can wrap mid-word; `title_lines` keeps it to two lines, and
a smaller `title_size` is the lever if a screen needs one.

## Fonts

Text nodes take Mob's `font` key; `font_family` on a Text is ignored by Mob's renderer. The
`subtitle_font` prop is mapped to `font`.
