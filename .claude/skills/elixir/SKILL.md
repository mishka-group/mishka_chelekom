---
name: elixir
description: "Understand, write, test, and maintain Elixir code. Start with a plain-language goal for project orientation, read-only quality assessment, release readiness, contracts, debugging, test coverage, optional Usage Rules setup, OTP design, or package work. Accepts read-only requests."
metadata:
  version: "0.8.0"
  kata-argument-hint: "[goal]"
  schema: kata.skill/v1
  subject: software-engineering
  practice: maintain
  object: elixir-code
  profile: bounded-execution
  authority: local-write
  consumes: "elixir-codebase, work-request"
  produces: "verified-change, design-assessment"
  language: elixir
---

# Elixir

Give the developer a checked result or a source-backed explanation. Report
the evidence and any check that remains open.

## Select a method

- `$elixir <goal>` starts with the result the user asks for. A bare `$elixir`
  uses a clear goal in context. Ask for one when none is clear.
- Exact `$elixir help` shows [the starter menu](references/registry.md#elixir-help)
  and stops. Exact `$elixir help advanced` shows
  [the full method list](references/registry.md#elixir-help-advanced) and stops.
- Use the [registry](references/registry.md) to select a named method or match
  a plain-language goal. For “assess this project’s quality”, use the
  [read-only assessment](references/quality-checks.md#assess-project-quality).
  If no specialist fits, use the loop below directly.

Use plain language when experience is unknown. Explain an Elixir term when
it first matters to the task. For a developer who asks to learn, show a small
example from the work and one way to check it. Give a concise result when the
developer asks for one.

## Understand → Write → Verify

1. **Understand.** Find the Mix root and affected app or files. Read the
   project instructions, supported Elixir and OTP versions, configuration,
   and established checks. Trace the normal caller and affected success and
   failure paths. Identify who owns state and effects. Use the locked or
   installed versions to select relevant
   [package guidance](references/design-review/references/package-index.md).
   Use the bundled Jido guidance for Elixir work in a Jido project.
2. **Write.** Use the [change guide](references/write.md) and the selected
   method. Preserve current contracts and unrelated edits. Apply only
   confirmed fixes and authorized refinements. Obtain a decision before
   changing a public contract unless the request grants that change.
3. **Verify.** Use the project's checks and the
   [verification guide](references/verify.md). If the change causes a failed
   check, diagnose it, correct it, and repeat the affected checks. Report
   the result, commands, observations, and any verification limit.

## Keep authority with the request

Skip Write for inspection, diagnosis, explanation, or explicit read-only
requests. Preserve the target worktree, including generated files, and live
systems. Inspect commands, aliases, and examples before running them. Use
an isolated copy for read-only checks that would write or run project code.
Report any check you cannot run safely. A method inherits the request's
authority. Dependency installs, Git changes, and live-system changes need
an explicit grant that covers the action.
