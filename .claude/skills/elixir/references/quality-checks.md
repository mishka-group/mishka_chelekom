# Code quality

Start with project policy. Read the instructions, Mix project, supported
versions, aliases, tool settings and continuous integration (CI) workflows.
For a specific warning, go directly to [checks](#checks). For agent guidance
such as Usage Rules, use [Setup](methods/setup/method.md).

## Assess project quality

Keep the project unchanged. Identify the app, revision, users and failure
cost. Include the umbrella root and each affected app. From a trusted
directory, use an installed Elixir 1.18 or later for the
[static inventory](../scripts/assess.exs). Supply the skill directory and
one Mix root as absolute paths. The target can use an older Elixir version.

```sh
elixir "$SKILL_DIR/scripts/assess.exs" "$MIX_ROOT"
elixir "$SKILL_DIR/scripts/assess.exs" --json "$MIX_ROOT"
```

The script reads literal Mix settings, selected dependencies and aliases,
file names and GitHub Actions line hints. It does not load Mix or run tasks.
Each row gives the source, kind and detail. Mix lines point to the enclosing
function. The script omits most arguments. It skips links inside the root
and limits each source to 1 MiB. Exit 2 means invalid input. Exit 0 means
the scan completed. If Elixir is unavailable, inspect the files directly.

Check each hint in context. Review strings, comments, disabled rules,
environment filters, aliases, shell exit handling, path filters, matrix
entries and shared workflows at the selected revision. Inspect other CI
systems manually. A missing hint proves nothing. Use existing logs for the
same revision. Follow the skill's isolation rule for any additional runs.

Return a short table with one row per applicable area below. Cite a file
and line, command result or run for each claim. Record four separate facts.

- **Configured** means the rule or command applies in this environment.
  A dependency or settings file alone is insufficient.
- **Enforced** means failure blocks the named step, job or merge. Identify
  the boundary. Verify required status checks before claiming a merge gate.
- **Executed** requires evidence that the check ran with the stated scope.
- **Passed** requires its actual result. Separate skips and advisory findings
  from success. Mark each unsupported fact unknown.

Separate confirmed gaps against policy or required behavior from unknowns.
Rank actions by impact and likelihood. For each, state the failure it can
prevent, setup and recurring cost, smallest change and acceptance check.
Give the commands used, checks omitted, reasons and remaining decisions.
For example, a muted Credo pass can expose issues while a separate priority
filter blocks only selected findings. Check both results before proposing
a stricter rule.

## Checks

| Area | Evidence to inspect |
| --- | --- |
| Build | Check formatter inputs and `mix format --check-formatted`. Check compiler warnings, clean builds and the project's warnings policy. |
| Behavior | Review [ExUnit examples](verify.md#examples), error paths and recovery. Compare [coverage](methods/coverage/method.md) for the same scope, exclusions and threshold with ExCoveralls or the configured tool. |
| Static analysis | Check active Credo profiles, priorities and exit flags. Trace Dialyzer warnings to callers. Include the cost of building and caching its persistent lookup table. Review Doctor documentation and typespec rules against the public API. |
| Boundaries | Use `mix xref graph` or `mix xref callers Module` where supported. Separate compile, export and runtime edges. Review [OTP ownership](design-review/method.md) and [dead code](dead-code.md) before removal. |
| Dependencies | Check the lockfile, installed Hex version and `mix help hex.audit`. [Hex 2.8](https://hex.hexdocs.pm/Mix.Tasks.Hex.Audit.html) checks both retirements and security advisories. Review flags, exclusions, data freshness and network limits before recommending another tool. |
| Delivery | Check supported Elixir/OTP pairs, [contracts](#contracts) and [release readiness](verify.md#release-readiness). |

Use the project command after you inspect its effects. For a repair, trace
the cause, apply the authorized correction and repeat the affected checks.
Report missing tools and continue with available evidence.

## Adopt checks in stages

Select by risk. Keep existing rules, exclusions and thresholds. Get an
explicit grant for dependency changes, installs or semantic edits. Measure
the baseline first. Try one new check as advisory, inspect false positives
and cost, then agree on what should block a change. Keep existing gates.

- **Essential.** Keep local feedback fast with formatting, compilation and
  focused tests. Check the relevant suite and warning policy on pull requests.
- **Production.** Add checks for recovery, compatibility, dependencies,
  coverage and static analysis where they reduce risk. Run slow checks in
  extended jobs when policy permits. Give each failure an owner.
- **High assurance.** Select critical obligations for mutation tests,
  [bounded properties and fuzzing](property-and-fuzz.md) or
  [small laws with Lynx](lean-proofs.md). Budget compute and review time.
- **Libraries.** Add consumer and package checks at release time when
  applicable. Follow the project's public compatibility policy.

For architecture risks, consider [Reach](https://github.com/elixir-vibe/reach).
Report architecture violations and code smells separately. Check the locked
version and active settings. In Reach 2.8.4, `--smells` can report findings
and exit successfully. Check for `--strict` or `smells: [strict: true]`
before treating smells as a blocking check.

Review duplicate logic with [ExDNA](https://github.com/elixir-vibe/ex_dna).
Inspect individual [ExSlop](https://github.com/elixir-vibe/ex_slop) Credo
rules before enabling them. [Vibe Kit](https://github.com/elixir-vibe/vibe_kit)
installs conventions. Review its proposed changes in isolation with permission.
For a [Burnish](https://github.com/QuinnWilton/burnish) trial, use `:same`
on a small sample. Review macro boundaries, evaluation order, exceptions
and effects. Check the diff and tests. A rewrite proof covers only the
modeled rule and assumptions. Avoid automatic application.

## Contracts

1. Name one observable promise, its caller, inputs, errors and effects.
   Map each obligation to an assertion and a failure example. Include
   retries, duplicate delivery and recovery when applicable.
2. Trace test selection and results. With [Covenant](https://github.com/tools4imps/covenant),
   check the locked tasks and the active environment. Resolve `root`,
   `contracts_dir` and `test_paths` from project configuration. The scan
   checks only common paths. Follow aliases such as `test.contracts` to
   the actual task. Separate document alignment and static tag coverage
   from passing contract tests. Check the locked version for `--no-run`.
   When it reuses prior results, verify the original run before giving
   credit. Identify active obligations, retired
   obligations, exceptions and skipped tests. Use a coverage report only
   if you can tie it to the same code, test selection and completed run.
   Mark stale or unverified results unknown.
3. For an authorized mutation trial, start with passing tests in an isolated
   copy. Limit the component, mutations and time. Check which assertions
   detect each change. Check mutation records against the same baseline.
   List surviving changes and affected obligations. Check for equivalent
   behavior or weak assertions. Report untested obligations and the cost of repeated runs.
