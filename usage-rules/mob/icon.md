# icon (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/icon

One glyph from the app's icon font, at a size and colour. See [README](README.md) for the rules every
Mob component shares.

## Generate
`mix mishka.ui.gen.mob icon` → `lib/<app>/components/icon.ex`, tag `<Icon />`. With
`--module-prefix mishka_` it is `<MishkaIcon />`.

## What it renders

A single `text` node: the glyph, `:lg`, `:on_surface`, `max_lines` 1, `font` `"symbols"` (or
`"symbols_filled"` with `fill: true`).

An icon is a character. The app must ship the symbol face at its root; this component names it and
draws nothing else. A tappable glyph with a 44pt target is `MishkaActionIcon`, not this.

## Fonts

The node takes Mob's `font` key. `font_family` on a Text is ignored by Mob's renderer; the
`font_family` prop here is mapped to `font`.
