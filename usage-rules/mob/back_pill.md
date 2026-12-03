# back_pill (mob)

**Documentation:** https://mishka.tools/chelekom/docs/mob/back-pill

The floating back control: a chevron and the name of the place back goes. See [README](README.md)
for the rules every Mob component shares.

## Generate
`mix mishka.ui.gen.mob back_pill` → `lib/<app>/components/back_pill.ex`, tag `<BackPill />`. With
`--module-prefix mishka_` it is `<MishkaBackPill />`.

## What it renders

```
row  fill_width, padding_left 21, padding_right 21, padding_top 64
├── row  height 44, radius 22, surface_raised, padding 13/16, on_tap
│   ├── text chevron (`glyph`, 17pt)
│   ├── spacer 6
│   └── text label (13.5pt semibold, -0.01em)
└── spacer weight 1
```

A Row, not a Box: a Box without a numeric width fills its parent. `glyph` is a prop because a
character does not mirror under RTL; pass the forward chevron from an RTL app. `on_tap` and every
measurement are props.
