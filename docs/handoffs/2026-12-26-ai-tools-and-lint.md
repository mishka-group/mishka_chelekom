# Handoff: newest dependencies, the shared AI tools, and a clean scan

## Done

- `9deca138`, `3de160cb` (on `master`, pushed without a PR, see `FRICTION.md`): every Hex dependency at its newest
  release, `plug` 1.21, Credo clean in the library and the Mob app.
- Branch `chore/ai-tools`: the tools of my-ai-project-setup the library missed (Credence, recon, erlfmt, the house
  Credo checks, `.ex_dna.exs`, `.tool-versions`, the REUSE workflow, `usage_rules` sync), their findings fixed in
  `lib/`, `test/` and `mix.exs`, and the headless stylesheet of `development/web` regenerated for `igniter_css` 1.2.0.

## Checks

On Elixir 1.20.5, OTP 29:

- `mix ci`: passed, 1073 tests.
- `development/mob`, `mix precommit`: passed, 2456 tests.
- `.github/scripts/web_harness.sh`: passed, 449 tests (run before the stylesheet was regenerated).
- `idempotency_check.exs`: passed.
- No device and no browser run. GitHub CI has not run on this branch.

## Files for agents

- Skill: not needed, no rule of it changed.
- Shapes: not needed, none added.
- Guide: `docs/agents/recon.md`, `debugging-tools.md`, `generators.md`, `docs/guardrails.md`,
  `docs/principles/style.md` updated.
- Usage rules: not needed, nothing a caller uses changed.
- Glossary, ADR: not needed.
- Friction: updated. Todo: updated. Index: updated.
- Shared files: not needed, they were copied from my-ai-project-setup, none was made better here.

## Guessed

[../../FRICTION.md](../../FRICTION.md), the rows of 2026-12-26.

## Next

- Push `chore/ai-tools` and open its PR.
- The two apps under `development/` did not take the new tools.

## Questions for the owner

- `9deca138` and `3de160cb` are on `master` without a PR. Keep them, or revert and bring them through one?
