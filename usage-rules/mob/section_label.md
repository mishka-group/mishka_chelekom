# section_label (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/section-label

The line above a group: a short rule, a small tracked label and an optional trailing control. See
[README](README.md) for the rules every Mob component shares.

## Generate
`mix mishka.ui.gen.mob section_label` → `lib/<app>/components/section_label.ex`, tag
`<SectionLabel />`. With `--module-prefix mishka_` it is `<MishkaSectionLabel />`.

## What it renders

```
column
├── row  rule 13×2 · spacer 9 · text (:xs, :semibold, 0.16em, :muted) · spacer weight 1 · trailing
└── spacer `tail` (omitted at 0)
```

`uppercase` is a plain upcase, not a locale-aware one: a script without case is untouched by it, but a
Persian label holding a Latin trade name is not — pass the label already cased when the locale
matters.

## Fonts

Text nodes take Mob's `font` key. `font_family` on a Text is ignored by Mob's renderer; this
component maps its `font_family` prop to `font` for you.

## Props summary

`label`, `dash`, `dash_color` (`:primary`), `dash_width` 13, `dash_height` 2, `gap` 9, `text_size`
`:xs`, `font_weight` `:semibold`, `letter_spacing` 0.16, `color` `:muted`, `uppercase` false,
`trailing`, `trailing_tap`, `trailing_size` `:sm`, `trailing_color` `:muted`, `tail` 0.
