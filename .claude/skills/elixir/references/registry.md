# Elixir method registry

## Elixir help

Give the user this menu for exact `$elixir help`. End after the menu.

- **Understand a project** — `$elixir show me where to start in this repo`
- **Assess quality** — `$elixir assess this project’s quality`
- **Change and test code** — `$elixir fix this failing test and explain why it failed`
- **Set up project guidance** — `$elixir set up this project for AI-assisted Elixir work`

Start with `$elixir <goal>`. Add `read only` for a report. Use
`$elixir help advanced` to see the full method list.

## Elixir help advanced

For exact `$elixir help advanced`, show the method list and examples below.
Show how to select a method with `$elixir use <method> to <goal>`. End
after the menu.

| Method | Use when the result needs | Example |
| --- | --- | --- |
| [`understand-project`](methods/understand-project/method.md) | A map of the project or a source-backed explanation of how a path works. | `$elixir show me where to start in this repo` |
| [`debug`](methods/debug/method.md) | A supported cause or a repair for a specific failure. | `$elixir fix this failing test and explain why it failed` |
| [`coverage`](methods/coverage/method.md) | A coverage report, tests for gaps, or a verified coverage target. | `$elixir raise test coverage for Billing` |
| [`setup`](methods/setup/method.md) | An assessment, configuration, installation, or refresh of project guidance for agents. | `$elixir set up this project for AI-assisted Elixir work` |
| [`design-review`](design-review/method.md) | Evidence about boundaries, contracts, OTP ownership, or design choices. | `$elixir review this worker's supervision and restart behavior` |
| [`dead-code`](dead-code.md) | Evidence of unreachable code or an authorized removal. | `$elixir find dead code in Billing` |
| [`quality`](quality-checks.md) | A read-only assessment, an adoption plan, or a specific check or fix. | `$elixir what should we check before merging?` |
| [`property-tests`](property-and-fuzz.md) | A property, generated inputs, or a fuzz test. | `$elixir add a round-trip property test for the encoder` |
| [`lean-proofs`](lean-proofs.md) | Lynx setup or a Lean proof of an Elixir property. | `$elixir prove that this reducer preserves the balance invariant with Lynx` |

## Select and apply

1. Match the exact help forms against the invocation arguments. For a
   leading `use <method>`, match the full method name. Use the goal and
   target from context if they are clear. When the name identifies a
   package in the project, route the result with that package's guidance.
   For an unknown method name, report it and point to advanced help.
2. Use Quality for project health and check selection. For “which promises
   have tests?”, use its [contracts procedure](quality-checks.md#contracts).
   For “can we ship?”, use [release readiness](verify.md#release-readiness).
   Both are read-only unless the request grants more authority.
   For other requests, match the result to the most specific method. A
   failing test calls for Debug. Raising coverage calls for Coverage.
   Creating a plain Mix project follows the normal Elixir loop. Setting up
   guidance for agents calls for Setup. Use the normal loop when it is
   enough. Ask about scope only if a choice changes what the user receives.
3. Read the selected procedure and only the relevant references. Apply
   package guidance to the affected code and version. Use a second method
   when the request has a distinct result that needs it.
4. Take authority from the request. For example, finding coverage gaps and
   raising coverage both use Coverage. The first returns evidence in
   read-only mode. The second permits tests in the requested scope.

Use the [routing cases](routing-cases.md) when changing method selection.
