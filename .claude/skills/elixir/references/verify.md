# Verify behavior

## Examples

Find the public example closest to the changed behavior. Use a doctest for a
small, deterministic example. Use an existing runnable example or an
integration test for behavior that needs supervision, setup, or effects.
Exercise the public entry point with representative inputs. Check meaningful
outputs and effects, including cleanup. Use isolated services or fixtures
when the example can modify data or contact an external service.

## ExUnit and coverage

- Run focused ExUnit files or cases first. Check the public contract, including
  relevant failure and recovery paths. For concurrent behavior, synchronize
  with messages or observable state.
- Use the project's coverage command or `mix test --cover` where supported.
  Read the report alongside the implementation. Exercise meaningful gaps,
  such as error handling, cancellation, or compatibility with existing data.
  A coverage percentage measures execution. Check assertions for evidence
  that the required behavior is correct.
- Broaden the run when the change affects shared code, umbrella boundaries,
  or public contracts. Use the configured formatting, compilation, and
  quality checks. Note which checks passed or could not run.

## Release readiness

For a readiness request, use the [quality evidence rules](quality-checks.md#assess-project-quality).
Keep the review read-only. Identify the exact revision, release target,
supported versions and required jobs. Report blockers, unknowns and a
recommendation. A readiness request gives no authority to tag, publish or deploy.

1. Check the version, change log, migration notes, public examples and
   compatibility with previous callers and data. Verify the required
   Elixir/OTP combinations and extended checks against this revision.
2. For a library, inspect the package manifest, dependency ranges, license,
   docs and exclusions. When permitted, build with the project's package
   command (for example, `mix hex.build`) in an isolated copy. Inspect the
   archive for missing files and secrets. Use the unpacked package in a
   clean consumer with its own dependency resolution. Compile and exercise
   a public example without development dependencies or local overrides.
3. For an OTP release, check production configuration, startup, shutdown,
   recovery and rollback with isolated services. State which steps have
   run and which still need a suitable environment.
