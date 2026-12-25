# Known gaps

A gap (something that cannot be done yet, or a proposed decision the code does not follow) has a line here. Delete the
line and every mention of the gap in the commit that fixes it.

- [ ] The shared checks of my-ai-project-setup (its Credo checks, Credence, the policy check, the usage-rules links, recon and
  erlfmt as dependencies) are not here yet; then `docs/guardrails.md` gets their rows.
- [ ] `mix ci` does not run `mix spark.formatter --check` and `mix spark.cheat_sheets --check` for `MishkaChelekom.Kit.Dsl`.
- [ ] `credo --strict` runs in `mix ci` and not in CI: it reports two warnings in `test/` (`.github/workflows/ci.yml`).
- [ ] The files written before `REUSE.toml` came have no SPDX header, so `reuse lint` names them. The vendored scripts in
  `development/web/assets/vendor` need their own licence there.
- [ ] No telemetry is emitted (hard rule 20).
- [ ] `development/mob/MISHKA_MOB_INTEGRATION.md` was written before the app, at Mob 0.6.18. What it says Mob cannot do is old.
- [ ] What iOS draws otherwise than Android, in Mob itself: `development/mob/IOS_TODO.md`.
- [ ] `files:` in `mix.exs` does not name `priv/mob`, which `mix mishka.ui.gen.mob` reads: from the Hex package the task finds no template.
