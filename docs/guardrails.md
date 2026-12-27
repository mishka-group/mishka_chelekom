# Guardrails

The full gate of the library is `mix ci` (it runs in the test env; the steps are the `ci` alias of `mix.exs`). CI on GitHub
(`.github/workflows/ci.yml`, see `.claude/skills/mishka-ci/`) runs all of them through the shared Mishka workflow, and more: the
rows marked CI. The two apps under `development/` have a gate of their own, `mix precommit` in their folder. No rule a tool holds
is repeated in `AGENTS.md`.

One-time per clone: `git config core.hooksPath .githooks`.

| Step | Tool | Catches |
|---|---|---|
| Dangerous git | `.claude/hooks/block-dangerous-git.sh` | push, hard reset, clean, forced branch delete by an agent. It matches text: the rule is what holds |
| Not to be undone | `permissions` in `.claude/settings.json` | a forced push, a lost stash, a Hex release, a read of a `.env` file; a PR merge asks |
| Commit hook | `.githooks/pre-commit` | format and `credo --strict` on staged files, those of `development/` left to its apps; `mix erlfmt --check` on staged Erlang files, which `mix ci` does not run |
| Push hook | `.githooks/pre-push` | says how far the branch is behind `master`, and that code changed with no test; it never stops a push |
| Audit | `mix hex.audit`, `mix deps.audit`; in CI also `mix deps.unlock --check-unused` | retired or vulnerable packages, unused locks |
| Audit, daily | `.github/workflows/hex-audit.yml` | an advisory published after the package was locked |
| Compile | `mix compile --warnings-as-errors` | every warning |
| Format | `mix format --check-formatted` | style drift, in the `.exs` of the styled components too |
| Spark DSL | `mix spark.formatter --check` and `mix spark.cheat_sheets --check` for `MishkaChelekom.Kit.Dsl` | a formatter entry or cheat sheet left behind |
| Lint | `mix credo --strict` (with `ex_slop` and `jump_credo_checks`, `.credo.exs`) | bugs, smells, patterns written by habit |
| Patterns | `mix mishka_chelekom.credence` (`test/support/mix/tasks/`); CI too | code that works but is written the slow or roundabout way |
| Security | `mix sobelow --config` (`.sobelow-conf`); CI: `.github/workflows/semgrep.yml` | unsafe code and config |
| Types | `mix dialyzer` (exceptions in `.dialyzer_ignore.exs`) | wrong shapes |
| Copies | `mix ex_dna --max-clones 0` | copied code |
| Licenses | `reuse lint` (`.github/workflows/reuse.yml`, by hand) | a file with no SPDX header or entry |
| Tests | `mix test`; in CI with `--warnings-as-errors` | behaviour |
| JavaScript | `cd priv/assets/js && node --test`; CI | a hook or an engine that broke |
| npm audit | CI, `retire` on `priv/assets/js` | a vulnerable script we ship |
| The web app | `.github/scripts/web_harness.sh`; CI | a generated component that does not compile or render |
| The native app | `mix precommit` in `development/mob`; CI | the same for the native ones, with no device |
| A device | `mix e2e` in `development/mob`; CI only for a release (a PR shows the job green with every step skipped) | what only a screen shows |

**What the first two rows do not hold.** Both match the text of a command, not what it does: a script, an
alias or `git -C <dir> push --force` passes, and an `Edit`
rule does not see a program that writes the file itself, nor a `Read` rule a `grep -r` or a script that prints it. They stop a slip. What must hold whoever runs
it needs branch protection on GitHub. A command that is refused goes to the owner, never to another
spelling. The settings count only in a session started at the root of this repo.

## Project checks

Rules no general tool knows become tests here. A `FRICTION.md` row seen twice becomes one.

| Check | Where | Catches |
|---|---|---|
| The files for agents are true | `test/mishka_chelekom/agent_files_test.exs` | a hard rule taken out, renamed or renumbered; a page under `docs/` the index cannot reach, an ADR missing from the list or a heading, a number used twice, a link or path to nothing; `AGENTS.md` over 2,600 words, a page of `docs/principles/` over 600 or without its line |
| The usage rules sync into a project | `mix test --include sync_integration`, by hand; needs the network | rules that `mix usage_rules.sync` cannot read |
| A second run changes nothing | `development/web/idempotency_check.exs`, in CI | a generator that is not idempotent; generated copies that are stale |
| Every component's files agree | `test/mishka_chelekom/catalog_integrity_test.exs` | a missing script, a dependency that is not there, a licence that is not free, an inline style, no docs facts |
| The options are what the template reads | `test/mishka_chelekom/component_attrs_test.exs` | an option in the docs that does nothing |
| A prefix holds | `test/mishka_chelekom/templates_prefix_consistency_test.exs` | a tag opened with the prefix and closed without it |
| One layout on every Elixir | `test/mishka_chelekom/template_format_stability_test.exs` | a clause the formatters of two versions write otherwise |
| Tailwind v4, and colours that exist | `test/mishka_chelekom/tailwind_v4_classes_test.exs`, `test/mishka_chelekom/theme_colours_test.exs` | a v3 class, a colour the theme has not |
| `priv/mob` is what the app has | `development/mob/test/mishka_mob/generated_components_test.exs`, `test/mishka_chelekom/generators/mob_test.exs` | a forgotten `mix mishka.mob.sync` |
