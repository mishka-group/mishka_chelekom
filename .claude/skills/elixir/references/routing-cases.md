# Elixir routing cases

Check these cases against [the registry](registry.md) and
[the skill](../SKILL.md) when the help or method selection changes.

| Request | Route and expected behavior |
| --- | --- |
| `$elixir help` | Show the four starter requests and the advanced help hint. End after the menu. |
| `$elixir help advanced` | Show the complete method list and named selection syntax. End after the menu. |
| `$elixir` after a request to test Billing | Use the Billing goal. With no clear goal, ask for one. |
| `$elixir show me where to start in this repo` | Understand Project. Show a source-backed project map and a safe first check. |
| `$elixir create a simple Mix project` | Use the normal loop for the requested project creation. |
| `$elixir fix this failing test and explain why it failed` | Debug. Reproduce the failure, apply the repair, and verify it. |
| `$elixir explain why this test fails` | Debug, read-only. Give cause and evidence. |
| `$elixir raise coverage in Billing` | Coverage. Measure, add behavior tests, and repeat the same measurement. |
| `$elixir find the biggest test coverage gaps` | Coverage, read-only. Use a disposable copy for a run that writes reports or runs project code. |
| `$elixir use coverage to check Billing, read only` | Select Coverage by name. Keep the target unchanged. |
| `$elixir use missing-method to check Billing` | Report that the method is unavailable and point to advanced help. |
| `$elixir use Ash to add a Billing action` in a project with Ash | Use the normal Elixir loop with Ash guidance for the locked version. |
| `$elixir set up this project for AI-assisted Elixir work` | Setup. Explain Usage Rules, inspect compatibility, and apply only authorized setup changes. |
| `$elixir install and configure Usage Rules for this app` | Setup. On a supported project, preview and verify the requested dependency and config changes. |
| `$elixir tell me whether project guidance is current` | Setup, read-only. Report the existing state and any proposed changes. |
| `$elixir find dead code in Billing` | Dead Code, read-only. Check dynamic and public callers before reaching a conclusion. |
| `$elixir review this worker's supervision and restart behavior` | Design Review, read-only. Check relevant runtime contracts and evidence. |
| `$elixir assess this project’s quality` | Quality, read-only. Report evidence by area, risks, unknowns, costs and next checks. |
| `$elixir use quality to plan stricter CI` | Quality. Stage checks against the baseline. Preserve thresholds. Make no edits. |
| `$elixir which obligations have passing tests?` | Quality, contracts procedure. Separate alignment from test results. |
| `$elixir can we ship this Hex library?` | Verify, release readiness. Check package and consumer evidence. Do not publish. |
| `$elixir explain this configured typespec warning` | Quality, read-only. Trace the warning to source and tool configuration. |
| `$elixir add a property test for the encoder` | Property Tests. Check the stated property with generated inputs and verify the result. |
| `$elixir set up Lynx for a Lean proof` | Lean Proofs. Use the formal verification procedure and the request's dependency limits. |
