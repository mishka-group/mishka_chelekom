# Handoff: the gaps closed before 0.0.11

## Done

- `priv/mob` is in the Hex package.
- `mix ci` checks the Kit DSL's formatter entry and cheat sheet; both were stale and are rewritten.
- `reuse lint` passes: `REUSE.toml` covers the older files and the vendored ones.
- The CMS export emits `[:mishka_chelekom, :export, :component]`. MCP tool calls were already covered by `anubis_mcp`.
  The generator tasks emit nothing: a one-shot task has nobody to attach.
- `development/mob/MISHKA_MOB_INTEGRATION.md`, the old first plan, is deleted (git keeps it).

## Checks

- `mix ci` (Elixir 1.20.5, OTP 29): passed, 1074 tests. `reuse lint`: passed.
- The built package, in a new project: `mix mishka.ui.gen.mob bar_chart` wrote the component and it compiled with `mob`.
- `development/mob` and `development/web` gates not run: only a Markdown file changed there. No device, no browser.

## Left

- `development/mob/IOS_TODO.md`: Mob's own iOS side.
- The version is `0.0.11` and the CMS bundles are re-exported; the release itself is the owner's.

## Files for agents

- Guide: `docs/agents/mob.md`, `docs/contracts.md`, `docs/guardrails.md`, `AGENTS.md`, `development/mob/CLAUDE.md`.
- Usage rules: telemetry section. Todo: updated. Friction: updated. Index: updated.
- Skill, Shapes, Glossary, ADR, Shared files: not needed.
