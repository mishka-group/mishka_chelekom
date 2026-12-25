---
name: coverage
description: "Find test coverage gaps or raise coverage with tests that check Elixir behavior."
---

# Test coverage

Coverage shows which code the tests executed. A test must also check what
the code returns or does.

1. **Measure.** Identify the app, module, or paths in scope. Read the
   project's CI and Mix aliases. Use its coverage command, or
   `mix test --cover` where supported. Record the command, test selection,
   and baseline for the same scope the final run will measure. Use any
   target the request or project sets. If the request is open-ended,
   improve meaningful uncovered behavior in the affected scope. Report
   the covered scope and the remaining gaps.
2. **Choose a gap.** Inspect uncovered lines and the public contract. Pick
   cases that could catch a defect, such as an invalid input, retry, or
   alternate result. In read-only mode, report the measurement and proposed
   cases. Use an isolated copy if the coverage run writes files or runs
   project code. Report any missing baseline.
3. **Test and remeasure.** For an authorized change, add tests with
   assertions about results or effects. Run the focused tests and repeat
   the baseline command with the same scope and settings. If a baseline
   exits because coverage is below the configured threshold, distinguish
   that from failing tests. Keep the threshold and exclusions in effect.
   When existing failures prevent a comparable run, report the limit and
   the checks that do pass.

Return before and after values for a measured change, the behavior covered,
the command, and any target that is still unmet. Use the
[verification guide](../../verify.md) for additional checks.
