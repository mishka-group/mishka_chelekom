# paragraph (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/paragraph

One block of body text with its typography as props. See [README](README.md) for the rules every Mob
component shares.

## Generate
`mix mishka.ui.gen.mob paragraph` → `lib/<app>/components/paragraph.ex`, tag `<Paragraph />`. With
`--module-prefix mishka_` it is `<MishkaParagraph />`.

## What it renders

A single `text` node: `:sm`, `:on_surface`, line-height 1.5, no line cap.

## Inline emphasis is not possible

Mob's `Text` takes one string and one style, and neither platform has an annotated-string node, so a
bold clause inside a sentence cannot be drawn by a component. Emphasis is a second paragraph.

## Fonts

The `font_family` prop is put on the node as Mob's `font`; `font_family` itself is ignored by Mob's
renderer.
