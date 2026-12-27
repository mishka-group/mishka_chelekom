# Friction log

A row for every guess, or every missing tool to see the real result. **Rows are never deleted**: closing a row fills
the last column with what catches it now, one of:

- `check:<name>`: a step in `mix ci`, a CI job, or a test
- `skill rule`: written in `AGENTS.md` or a skill
- `helper:<name>`: a test helper (its doc says what it does not prove)
- `decided`: a design choice, written where the code is
- `open`: nothing yet. An `open` row seen twice must become a `check`.

| Date | What was missing or guessed | Where | How it is caught now |
|---|---|---|---|
| 2026-12-26 | A regenerated file that changed after a dependency bump was reverted as noise; CI then failed on `master`. | `development/web/assets/vendor/mishka_chelekom_headless.css` | check:CI `extra-checks` (`idempotency_check.exs`); run it before handing over a dependency bump |
| 2026-12-26 | A branch made with `git worktree add -b <name> <path> origin/master` tracks `master`, so a plain push or a sync from it went to `master`. | git, a new branch | skill rule: `mishka-code-design`, "Git, commits and PRs" (`--no-track`) |
| 2026-12-26 | The MCP server test drew a random port from 5000 to 5999 and hit a local Postgres on 5432. | `test/mix/tasks/mishka.mcp.server_test.exs` | check:test (it takes a free port) |
| 2026-12-26 | Hard rule 20 says every step worth watching; I took that as the CMS export only, since `anubis_mcp` covers MCP tools and nobody attaches to a one-shot mix task. | `lib/mishka_chelekom/cms_bundle_exporter.ex` | decision: no event for the generator tasks, stated in `docs/handoffs/2026-12-26-release-gaps.md` |
| 2026-12-26 | A PR passed CI with no `CHANGELOG.md` line, no usage rule and a comment inside a function. | a contributor PR | decision: reviewed by hand against `docs/REVIEW.md` |
| 2026-12-26 | A rename of test data missed the list a device test filters on; device tests run only in a release, so it surfaced after the tag. | `development/mob/test/device/combobox_test.exs` | check:`android-e2e` in the release run (none before the tag) |
| 2026-12-27 | Device tests that type timed out on CI and were taken for a slow emulator. The keyboard was refused, and the native barrier waited 3 s after every key. Reproduced locally with a "System UI isn't responding" dialog in focus; that the same dialog is up on CI is a guess. | `development/mob`, `MobBridge.awaitNextFrame` | check:`android-e2e` (it hides such dialogs and prints the window in focus on a failure) |
| 2026-12-27 | "The native barrier did not answer" on a local emulator was put down to a slow computer; it then failed the release run. A page held the main thread for over 5 s, and the helper took the first empty answer as final. | `development/mob/test/support/device.ex` | helper:`MishkaMob.Device.sync/0` (it asks again for up to 15 s) |
| 2026-12-27 | The `android-e2e` jobs of two PRs were reported as passed. They are `release-only`: every step was skipped and GitHub shows success. | a PR's checks | skill rule: `mishka-release`, "Rehearse the tag" (a job counts by its test totals) |
