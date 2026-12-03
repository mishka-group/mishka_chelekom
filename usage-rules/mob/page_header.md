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
│   ├── text  title (:xl, :bold, :on_surface, max_lines 2, tracking -0.03, max_font_scale 1.6)
│   ├── spacer 5      (only when a subtitle exists)
│   └── text  subtitle (:sm, :muted, 1 line, `font`)
└── trailing node
```

`max_font_scale` exists because a 28sp display title at Android's 235% Dynamic Type wraps mid-word;
the cap scales the title less than body copy without freezing it. `max_font_scale: :none` lifts it.

## Fonts

Text nodes take Mob's `font` key; `font_family` on a Text is ignored by Mob's renderer. The
`subtitle_font` prop is mapped to `font`.
